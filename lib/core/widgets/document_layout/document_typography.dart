import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:transit/modules/document_layout/domain/document_layout.dart';
import 'document_bidi.dart';
import 'package:transit/modules/document_layout/domain/document_inline_resolution.dart';

/// Immutable V4 paragraph input. Physical preview scale is 2 px/mm.
/// No ambient Theme, MediaQuery, Directionality or application locale.
@immutable
class DocumentResolvedTypography {
  const DocumentResolvedTypography({
    required this.text, required this.locale, required this.direction,
    required this.style, required this.align, required this.wrap,
    required this.maxLines, required this.overflow, required this.rotation,
    required this.widthPx, required this.heightPx, this.inline,
  });
  final String text;
  final DocumentResolvedInlineText? inline;
  final Locale locale;
  final TextDirection direction;
  final TextStyle style;
  final TextAlign align;
  final bool wrap;
  final int? maxLines;
  final TextOverflow overflow;
  final int rotation;
  final double widthPx;
  final double? heightPx;
  static const scaler=TextScaler.noScaling;
  static const heightBehavior=TextHeightBehavior();
  static const widthBasis=TextWidthBasis.parent;
  bool get swapsAxes=>rotation==90||rotation==270;
  double? get paragraphWidthPx=>swapsAxes?heightPx:widthPx;
  double get layoutWidthPx=>!wrap&&overflow!=TextOverflow.ellipsis
    ? double.infinity : paragraphWidthPx??double.infinity;
  Alignment get physicalAlignment=>switch(align){
    TextAlign.left=>Alignment.centerLeft,
    TextAlign.right=>Alignment.centerRight,
    TextAlign.center=>Alignment.center,
    TextAlign.end=>direction==TextDirection.rtl?Alignment.centerLeft:Alignment.centerRight,
    _=>direction==TextDirection.rtl?Alignment.centerRight:Alignment.centerLeft,
  };
  TextSpan get span {
    final resolved = inline;
    if (resolved == null) return TextSpan(text:text,style:style);
    if (!resolved.canRender) throw StateError('richText.blocked');
    return TextSpan(style:style, children:[
      for (final run in resolved.runs)
        TextSpan(text:run.text, style:style.copyWith(
          color:Color(run.ink), fontSize:run.fontPt*2*25.4/72,
          fontWeight:run.bold?FontWeight.w700:FontWeight.w400,
          fontStyle:run.italic?FontStyle.italic:FontStyle.normal,
          decoration:run.underline?TextDecoration.underline:TextDecoration.none)),
    ]);
  }
  TextPainter painter({bool unrestricted=false})=>TextPainter(
    text:span, textDirection:direction, textAlign:align, locale:locale,
    textScaler:scaler, textHeightBehavior:heightBehavior,textWidthBasis:widthBasis,
    maxLines:unrestricted?null:maxLines,
    ellipsis:!unrestricted&&overflow==TextOverflow.ellipsis?'…':null);
  /// RichText avoids Text's implicit inherited maxLines, accessibility bold
  /// and text scaling. Only the document's explicit paragraph options apply.
  RichText paragraph({Key? key})=>RichText(key:key,text:span,
    textDirection:direction,textAlign:align,locale:locale,textScaler:scaler,
    textHeightBehavior:heightBehavior,textWidthBasis:widthBasis,
    softWrap:wrap,maxLines:maxLines,overflow:overflow);
  Widget framedParagraph({Key? key})=>RotatedBox(quarterTurns:rotation~/90,
    child:OverflowBox(alignment:physicalAlignment,minWidth:0,
      maxWidth:layoutWidthPx,minHeight:0,maxHeight:double.infinity,
      child:paragraph(key:key)));
}

Locale documentTypographyLocale(DocumentLocale locale)=>switch(locale){
  DocumentLocale.faAf=>const Locale('fa','AF'),
  DocumentLocale.psAf=>const Locale('ps','AF'),
  DocumentLocale.en=>const Locale('en'),
};

DocumentResolvedTypography documentResolveTypography({
  required DocumentLayoutDraft draft, required DocumentElement element,
  required String text, required DocumentCellStyle appearance,
  required DocumentDirection inheritedDirection,
  required double widthPx, double? heightPx, bool header=false, DocumentResolvedInlineText? cellInline,
}) {
  final portable=draft.portable!;
  final inline=cellInline??element.resolvedInlineText;
  if(inline?.canRender==false) throw StateError('richText.blocked');
  if (element.textRuns.isNotEmpty && (inline == null || !inline.canRender)) {
    throw StateError('richText.unresolved');
  }
  final paragraphText=inline?.text??text;
  final options=element.portable;
  final inherited=(element.kind==DocumentElementKind.group?options?.direction??inheritedDirection:inheritedDirection)==DocumentDirection.rtl
    ?TextDirection.rtl:TextDirection.ltr;
  final direction=switch(options?.textDirection??DocumentTextDirection.inherit){
    DocumentTextDirection.inherit=>inherited,
    DocumentTextDirection.ltr=>TextDirection.ltr,
    DocumentTextDirection.rtl=>TextDirection.rtl,
    DocumentTextDirection.auto=>documentFirstStrongDirection(paragraphText,inherited),
  };
  final align=switch(options?.textAlign??DocumentTextAlignment.inherit){
    DocumentTextAlignment.left=>TextAlign.left,
    DocumentTextAlignment.right=>TextAlign.right,
    DocumentTextAlignment.center=>TextAlign.center,
    DocumentTextAlignment.start=>TextAlign.start,
    DocumentTextAlignment.end=>TextAlign.end,
    DocumentTextAlignment.inherit=>switch(appearance.align?.name??element.style.alignment.name){
      'center'=>TextAlign.center,'end'=>TextAlign.end,_=>TextAlign.start,
    },
  };
  final base=element.style;
  final style=TextStyle(inherit:false,fontFamily:options?.fontFamily??'Vazir',
    color:Color(appearance.ink??base.ink),
    fontSize:(appearance.fontPt??base.fontPt)*2*25.4/72,
    fontWeight:(appearance.bold??(header||base.bold))?FontWeight.w700:FontWeight.w400,
    fontStyle:base.italic?FontStyle.italic:FontStyle.normal,
    height:appearance.lineHeight,letterSpacing:0,wordSpacing:0,
    decoration:TextDecoration.none);
  return DocumentResolvedTypography(text:paragraphText,inline:inline,locale:documentTypographyLocale(portable.locale),
    direction:direction,style:style,align:align,wrap:appearance.wrap??true,
    maxLines:appearance.wrap==false?1:appearance.maxLines,
    overflow:appearance.overflow==DocumentCellOverflow.ellipsis
      ?TextOverflow.ellipsis:TextOverflow.visible,
    rotation:options?.rotation??0,widthPx:widthPx,heightPx:heightPx);
}

/// Actual paragraph advances and line heights, not the allocated box size.
/// Unrestricted pass keeps the authored wrap constraint but ignores maxLines
/// and ellipsis so undisplayed content has an independently reported extent.
DocumentContentMetrics? documentMeasureTypography(DocumentResolvedTypography input) {
  if(!input.widthPx.isFinite||input.widthPx<=0||
      (input.heightPx!=null&&(!input.heightPx!.isFinite||input.heightPx!<=0)))return null;
  final painted=input.painter(), full=input.painter(unrestricted:true);
  try{
    painted.layout(maxWidth:input.layoutWidthPx);
    full.layout(maxWidth:input.wrap?(input.paragraphWidthPx??double.infinity):double.infinity);
    double advances(TextPainter p)=>p.computeLineMetrics().fold<double>(0,
      (w,line)=>math.max(w,line.width));
    final requiredW=advances(full), requiredH=full.height;
    final paintedW=painted.width, paintedH=painted.height;
    final rw=input.swapsAxes?requiredH:requiredW;
    final rh=input.swapsAxes?requiredW:requiredH;
    final pw=input.swapsAxes?paintedH:paintedW;
    final ph=input.swapsAxes?paintedW:paintedH;
    final result=DocumentContentMetrics(requiredWidthMm:requiredW/2,
      requiredHeightMm:requiredH/2,rotatedWidthMm:rw/2,rotatedHeightMm:rh/2,
      renderedWidthMm:pw/2,renderedHeightMm:ph/2,
      availableWidthMm:input.widthPx/2,availableHeightMm:input.heightPx==null?null:input.heightPx!/2,
      paragraphWidthMm:input.paragraphWidthPx==null?null:input.paragraphWidthPx!/2,
      horizontalOverflow:rw>input.widthPx+1e-8,
      verticalOverflow:input.heightPx!=null&&rh>input.heightPx!+1e-8,
      truncated:painted.didExceedMaxLines);
    return result.isValid?result:null;
  }finally{
    painted.dispose();full.dispose();
  }
}
