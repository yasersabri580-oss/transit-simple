import 'package:transit/modules/document_layout/domain/document_inline_resolution.dart';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:transit/modules/document_layout/domain/document_layout.dart';
import 'package:transit/modules/document_layout/presentation/document_layout_strings.dart';
import 'document_typography.dart';
import 'package:transit/modules/document_layout/domain/document_output_contract.dart';

/// The sample renderer and its measurement adapter share these exact labels,
/// font and table cells. The domain engine itself has no Flutter dependency.
TextStyle documentSampleTextStyle(BuildContext context,DocumentStyle style) =>
  (Theme.of(context).textTheme.bodyMedium??const TextStyle()).merge(TextStyle(
    fontFamily:'Vazir',color:Color(style.ink),fontSize:style.fontPt*2*25.4/72,
    fontWeight:style.bold?FontWeight.w700:FontWeight.w400,
    fontStyle:style.italic?FontStyle.italic:FontStyle.normal)).copyWith(inherit:false);

DocumentLayoutStrings documentSampleStrings(BuildContext context, DocumentLayoutDraft draft) =>
  draft.portable == null ? DocumentLayoutStrings.of(context) :
    DocumentLayoutStrings(documentLocaleTag(draft.portable!.locale));

TextDirection documentSampleDirection(BuildContext context, DocumentLayoutDraft draft) =>
  draft.portable == null ? Directionality.of(context) :
    draft.portable!.direction == DocumentDirection.rtl ? TextDirection.rtl : TextDirection.ltr;

Locale? documentSampleLocale(BuildContext context, DocumentLayoutDraft draft) =>
  draft.portable == null ? Localizations.maybeLocaleOf(context) :
    documentTypographyLocale(draft.portable!.locale);

DocumentDataProvider documentSampleProvider(BuildContext context,{DocumentLayoutDraft? draft})=>
  DocumentSampleProvider(draft==null?DocumentLayoutStrings.of(context).locale:
    documentSampleStrings(context,draft).locale);

TextStyle documentDataTextStyle(BuildContext context,DocumentStyle base,DocumentCellStyle appearance,{bool header=false}) {
  final original=documentSampleTextStyle(context,base);
  return original.copyWith(color:appearance.ink==null?null:Color(appearance.ink!),
    fontSize:appearance.fontPt==null?null:appearance.fontPt!*2*25.4/72,
    fontWeight:appearance.bold==null?(header?FontWeight.w700:null):
      appearance.bold! ? FontWeight.w700 : FontWeight.w400,height:appearance.lineHeight);
}
TextAlign documentDataTextAlign(DocumentStyle base,DocumentCellStyle appearance)=>
  switch(appearance.align?.name??base.alignment.name){'center'=>TextAlign.center,'end'=>TextAlign.end,_=>TextAlign.start};
int? documentDataMaxLines(DocumentCellStyle appearance)=>appearance.wrap==false?1:appearance.maxLines;

String documentSampleText(DocumentElement e, DocumentLayoutStrings s) =>
  switch(e.textMode) {
    DocumentTextMode.literal => e.text.isEmpty && e.sampleTitle ? s.manifest : e.text,
    DocumentTextMode.pageNumber => '${s.pageNumber} 1',
    DocumentTextMode.signature => s.signature,
    DocumentTextMode.binding => switch(e.field) {
      DocumentField.companyName => s.sampleCompany,
      DocumentField.manifestNumber => '${s.manifestNumber}: 001',
      DocumentField.driverName => s.sampleDriver,
      DocumentField.vehicleNumber => '${s.vehicleNumber}: 0123',
      DocumentField.cargoOrigin => s.sampleOrigin,
      DocumentField.cargoDestination => s.sampleDestination,
    },
  };

String documentSampleTableTitle(DocumentElement e, DocumentColumn c,
    DocumentLayoutStrings s) =>
  e.columnTitles[c]?.trim().isNotEmpty == true ? e.columnTitles[c]! :
  switch(c) {
    DocumentColumn.item => s.item, DocumentColumn.quantity => s.qty,
    DocumentColumn.unit => s.unit, DocumentColumn.description => s.description,
  };

String documentSampleTableCell(DocumentColumn c, int row,
    DocumentLayoutStrings s) => switch(c) {
  DocumentColumn.item => row == 0 ? s.sampleItemOne : s.sampleItemTwo,
  DocumentColumn.quantity => row == 0 ? '12' : '24',
  DocumentColumn.unit => row == 0 ? s.sampleUnitOne : s.sampleUnitTwo,
  DocumentColumn.description => s.sampleDescription,
};

/// Normalize legacy cargo columns and typed tables into one preview contract.
/// Old enum IDs, titles, weights and two-line cell policy remain unchanged.
DocumentTableData documentSampleTableData(DocumentElement e,DocumentLayoutStrings s,
    DocumentDataProvider provider){
  final spec=e.data;
  if(spec?.dataset!=null)return documentTableData(spec!,provider,elementStyle:e.style);
  if(documentBlankOutput(provider))return documentOutputStaticTable(e,provider);
  const body=DocumentCellStyle(maxLines:2);
  const header=DocumentCellStyle(maxLines:2,bold:true);
  if(provider is DocumentRuntimeDataProvider) {
    return documentTableData(DocumentDataSpec(dataset:'cargo',columns:[
      for(final c in e.columns)DocumentDataColumn(id:c.name,field:c.name,
        title:documentSampleTableTitle(e,c,s),weight:e.columnWeights[c]??1,
        header:header,body:body),
    ]),provider);
  }
  return DocumentTableData([
    for(final c in e.columns)DocumentDataColumn(id:c.name,field:c.name,
      title:documentSampleTableTitle(e,c,s),weight:e.columnWeights[c]??1,
      header:header,body:body),
  ],[
    for(var row=0;row<2;row++)[
      for(final c in e.columns)DocumentResolvedCell(documentSampleTableCell(c,row,s),body),
    ],
  ],const {},null);
}
DocumentResolvedCell documentSampleTableHeader(DocumentElement e,DocumentDataColumn column,
    DocumentDataProvider provider)=>documentOutputTableHeader(e,column,provider);

/// Portable image placeholder uses the same explicit row/column decision in
/// measurement and the Canvas. Width and height here are physical preview px.
const documentPlaceholderIconPx = 16.0;
const documentPlaceholderGapPx = 3.0;

String? documentPortablePlaceholderLabel(DocumentElement e, DocumentLayoutStrings s) =>
  !documentIsFlowRegion(e.region) ? null :
    e.imageSource == DocumentImageSource.companyLogo ? s.companyLogo : s.imageMissing;

/// Resolves only saved literal translations. Generated sample labels and
/// typed projections already have a document-locale source.
String documentPortableSampleText(DocumentLayoutDraft draft,DocumentElement e,
    DocumentLayoutStrings strings) {
  final value=documentSampleText(e,strings);
  return e.portable?.textFor(draft.portable!.locale,value)??value;
}

({bool inline, double heightPx, DocumentResolvedTypography? typography,
  DocumentContentMetrics? metrics}) documentPortablePlaceholderLayout(
    BuildContext context, DocumentLayoutDraft draft, DocumentElement e, double widthPx,
    {double? heightPx,DocumentDirection? inheritedDirection}) {
  final direction=inheritedDirection??draft.portable!.direction;
  final label=documentPortablePlaceholderLabel(e,documentSampleStrings(context,draft));
  DocumentContentMetrics iconOnly()=>DocumentContentMetrics(
    requiredWidthMm:documentPlaceholderIconPx/2,requiredHeightMm:documentPlaceholderIconPx/2,
    rotatedWidthMm:documentPlaceholderIconPx/2,rotatedHeightMm:documentPlaceholderIconPx/2,
    renderedWidthMm:documentPlaceholderIconPx/2,renderedHeightMm:documentPlaceholderIconPx/2,
    availableWidthMm:widthPx/2,availableHeightMm:heightPx==null?null:heightPx/2,
    horizontalOverflow:widthPx<documentPlaceholderIconPx,
    verticalOverflow:heightPx!=null&&heightPx<documentPlaceholderIconPx);
  if(label==null)return (inline:true,heightPx:documentPlaceholderIconPx,
    typography:null,metrics:iconOnly());
  final appearance=e.data?.appearance??const DocumentCellStyle();
  DocumentResolvedTypography resolve(double width,DocumentCellStyle style)=>
    documentResolveTypography(draft:draft,element:e,text:label,appearance:style,
      inheritedDirection:direction,widthPx:width);
  final natural=resolve(math.max(1.0,widthPx),
    appearance.merge(const DocumentCellStyle(wrap:false,overflow:DocumentCellOverflow.clip)));
  final full=documentMeasureTypography(natural);
  final inline=full!=null&&widthPx>=documentPlaceholderIconPx+documentPlaceholderGapPx+
    math.max(full.requiredWidthMm,full.renderedWidthMm)*2;
  final typography=resolve(math.max(1e-8,inline?widthPx-documentPlaceholderIconPx-documentPlaceholderGapPx:widthPx),appearance);
  final labelMetrics=documentMeasureTypography(typography);
  if(labelMetrics==null)return (inline:inline,heightPx:documentPlaceholderIconPx,
    typography:typography,metrics:null);
  double totalW(double labelWidth)=>inline?documentPlaceholderIconPx+documentPlaceholderGapPx+labelWidth:
    math.max(documentPlaceholderIconPx,labelWidth);
  double totalH(double labelHeight)=>inline?math.max(documentPlaceholderIconPx,labelHeight):
    documentPlaceholderIconPx+labelHeight;
  final rw=totalW(labelMetrics.requiredWidthMm*2),rh=totalH(labelMetrics.requiredHeightMm*2);
  final pw=totalW(labelMetrics.renderedWidthMm*2),ph=totalH(labelMetrics.renderedHeightMm*2);
  return (inline:inline,heightPx:ph,typography:typography,metrics:DocumentContentMetrics(
    requiredWidthMm:rw/2,requiredHeightMm:rh/2,rotatedWidthMm:rw/2,rotatedHeightMm:rh/2,
    renderedWidthMm:pw/2,renderedHeightMm:ph/2,availableWidthMm:widthPx/2,
    availableHeightMm:heightPx==null?null:heightPx/2,
    horizontalOverflow:rw>widthPx+1e-8||labelMetrics.horizontalOverflow,
    verticalOverflow:heightPx!=null&&rh>heightPx+1e-8,truncated:labelMetrics.truncated));
}

/// Shared V4 content adapter. All returned extents are mm; only the Flutter
/// paragraph contract converts to preview pixels. No real data or I/O.
DocumentContentMeasure2D documentSampleMeasure2D(BuildContext context,
    DocumentLayoutDraft draft,{DocumentDataProvider? provider,
      bool Function(DocumentElement)? includeTableHeader}){
  final strings=documentSampleStrings(context,draft);
  final source=provider?.runtimeType==DocumentSampleProvider?documentSampleProvider(context,draft:draft):
    provider??documentSampleProvider(context,draft:draft);
  return (element,widthMm,heightMm,direction){
    if(!widthMm.isFinite||widthMm<=0||
        (heightMm!=null&&(!heightMm.isFinite||heightMm<=0)))return null;
    final appearance=element.data?.appearance??const DocumentCellStyle();
    DocumentContentMetrics? paragraph(String text,DocumentCellStyle style,double width,
        {double? height,bool header=false,DocumentResolvedInlineText? cellInline})=>documentMeasureTypography(
      documentResolveTypography(draft:draft,element:element,text:text,appearance:style,
        inheritedDirection:direction,widthPx:width*2,heightPx:height==null?null:height*2,
        header:header,cellInline:cellInline));
    DocumentContentMetrics aggregate(double rw,double rh,double pw,double ph,
        {bool horizontal=false,bool truncated=false})=>DocumentContentMetrics(
      requiredWidthMm:rw,requiredHeightMm:rh,rotatedWidthMm:rw,rotatedHeightMm:rh,
      renderedWidthMm:pw,renderedHeightMm:ph,availableWidthMm:widthMm,
      availableHeightMm:heightMm,horizontalOverflow:horizontal||rw>widthMm+1e-8,
      verticalOverflow:heightMm!=null&&rh>heightMm+1e-8,truncated:truncated);
    switch(element.kind){
      case DocumentElementKind.text:
      case DocumentElementKind.field:
        if (element.textRuns.isNotEmpty && element.resolvedInlineText?.canRender != true) return null;
        return paragraph(documentPortableSampleText(draft,element,strings),appearance,
          widthMm,height:heightMm);
      case DocumentElementKind.table:
        final data=documentSampleTableData(element,strings,source);
        final widths=data.widths(widthMm);
        if(widths==null)return null;
        final requiredColumns=List<double>.filled(widths.length,0);
        var requiredHeight=0.0,paintedHeight=0.0,requiredWidth=0.0;
        var horizontal=false,truncated=false;
        for(var row=(includeTableHeader?.call(element)??true)?-1:0;row<data.rows.length;row++){
          var rh=0.0,ph=0.0;
          for(var i=0;i<widths.length;i++){
            final value=row<0?documentSampleTableHeader(element,data.columns[i],source):data.rows[row][i];
            if(value.inline?.canRender==false)return null;
            final metric=paragraph(value.text,value.style,widths[i]-2,header:row<0,cellInline:value.inline);
            if(metric==null)return null;
            requiredColumns[i]=math.max(requiredColumns[i],metric.requiredWidthMm+2);
            rh=math.max(rh,metric.requiredHeightMm+2);
            ph=math.max(ph,metric.renderedHeightMm+2);
            horizontal=horizontal||metric.horizontalOverflow;
            truncated=truncated||metric.truncated;
          }
          requiredHeight+=rh;paintedHeight+=ph;
        }
        requiredWidth=requiredColumns.fold<double>(0,(n,w)=>n+w);
        final paintedWidth=widths.fold<double>(0,(n,w)=>n+w);
        if(data.message!=null){
          final metric=paragraph(data.message!,appearance,widthMm-2);
          if(metric==null)return null;
          requiredWidth=math.max(requiredWidth,metric.requiredWidthMm+2);
          requiredHeight+=metric.requiredHeightMm+2;
          paintedHeight+=metric.renderedHeightMm+2;
          horizontal=horizontal||metric.horizontalOverflow;
          truncated=truncated||metric.truncated;
        }
        return aggregate(requiredWidth,requiredHeight,paintedWidth,paintedHeight,
          horizontal:horizontal,truncated:truncated);
      case DocumentElementKind.image:
        final asset=element.imageSource==DocumentImageSource.localAsset?
          draft.assets[element.assetId]:null;
        if(asset!=null){
          final w=asset.widthPx,h=asset.heightPx;
          if(w==null||h==null||w<=0||h<=0)return null;
          // Fixed images retain explicit contain/cover/stretch semantics.
          final height=heightMm??widthMm*h/w;
          return aggregate(widthMm,height,widthMm,height);
        }
        if(draft.usesUniversalPaper && element.imageSource == DocumentImageSource.localAsset && element.assetId != null) {
          // A dangling reference is not an intentionally empty image slot.
          return null;
        }
        if(draft.usesUniversalPaper || documentBlankOutput(source)) {
          // V5 optional artwork has the same physical extent in authoring and output.
          // The editor badge is decoration, not measurable document content.
          final h = heightMm ?? element.style.heightMm;
          return aggregate(widthMm,h,widthMm,h);
        }
        return documentPortablePlaceholderLayout(context,draft,element,widthMm*2,
          heightPx:heightMm==null?null:heightMm*2,inheritedDirection:direction).metrics;
      case DocumentElementKind.group:
      case DocumentElementKind.line:
      case DocumentElementKind.box:
      case DocumentElementKind.spacer:
        return null;
    }
  };
}

/// No viewport dependency. TextPainter uses the same 2 px/mm coordinate
/// system and no text scaling as paper preview. Intrinsic height is the
/// content box only; the domain resolver adds borders and padding.
DocumentContentMeasure documentSampleMeasure(BuildContext context,
    DocumentLayoutDraft draft, {DocumentDataProvider? provider}) {
  if(draft.portable!=null){
    final measure=documentSampleMeasure2D(context,draft,provider:provider);
    final elements={for(final e in draft.elements)e.id:e};
    return (element,widthMm){
      final result=measure(element,widthMm,null,documentInheritedDirection(draft,element,elements));
      if(result==null||!result.isValid)return null;
      final ellipsis=element.data?.appearance.overflow==DocumentCellOverflow.ellipsis;
      if(element.kind==DocumentElementKind.table||!ellipsis){
        if(result.horizontalOverflow||result.truncated)return null;
      }
      return result.renderedHeightMm;
    };
  }
  final s=documentSampleStrings(context,draft);
  final resolvedProvider=provider??documentSampleProvider(context,draft:draft);
  final direction=documentSampleDirection(context,draft);
  final locale=documentSampleLocale(context,draft);
  (double,double,bool) textSize(String text,TextStyle style,double width,{int? maxLines,bool ellipsis=false}) {
    final painter=TextPainter(text:TextSpan(text:text,style:style),
      textDirection:direction,locale:locale,textScaler:TextScaler.noScaling,
      maxLines:maxLines,ellipsis:ellipsis?'…':null,textHeightBehavior:const TextHeightBehavior());
    try {
      painter.layout(maxWidth:math.max(0.0,width));
      return (painter.width,painter.height,painter.didExceedMaxLines);
    } finally {
      painter.dispose();
    }
  }
  // Historical v1-v3 adapter. Portable paragraphs use the contract above.
  double? measuredHeight(String text,TextStyle style,double width,DocumentCellStyle appearance) =>
    textSize(text,style,width,maxLines:documentDataMaxLines(appearance),
      ellipsis:appearance.overflow==DocumentCellOverflow.ellipsis).$2;
  return (element,widthMm) {
    if(widthMm<=0) return null;
    final appearance=element.data?.appearance??const DocumentCellStyle();
    final style=documentDataTextStyle(context,element.style,appearance);
    final width=widthMm*2;
    switch(element.kind) {
      case DocumentElementKind.text:
      case DocumentElementKind.field:
        final h=measuredHeight(documentSampleText(element,s),style,width,appearance);
        return h==null?null:h/2;
      case DocumentElementKind.table:
        final data=documentSampleTableData(element,s,resolvedProvider);
        final widths=data.widths(widthMm);
        if(widths==null)return null;
        var height=0.0;
        for(var r=-1;r<data.rows.length;r++){
          var rowHeight=0.0;
          for(var i=0;i<data.columns.length;i++){
            final column=data.columns[i];
            final cell=r<0?documentSampleTableHeader(element,column,resolvedProvider):data.rows[r][i];
            final w=widths[i]*2-4;
            if(w<=0)return null;
            final h=measuredHeight(cell.text,
              documentDataTextStyle(context,element.style,cell.style,header:r<0),w,cell.style);
            if(h==null)return null;
            rowHeight=math.max(rowHeight,h+4);
          }
          height+=rowHeight;
        }
        if(data.message!=null)height+=textSize(data.message!,style,width-4).$2+4;
        return height/2;
      case DocumentElementKind.image:
        final asset=element.imageSource==DocumentImageSource.localAsset ?
          draft.assets[element.assetId]:null;
        if(asset!=null) {
          final w=asset.widthPx,h=asset.heightPx;
          if(w==null||h==null||w<=0||h<=0) return null;
          return widthMm*h/w;
        }
        final label=element.imageSource==DocumentImageSource.companyLogo ?
          s.companyLogo:s.imageMissing;
        final (tw,th,_)=textSize(label,style,double.infinity);
        return math.max(16.0,th)*math.min(1.0,width/(19+tw))/2;
      case DocumentElementKind.group:
      case DocumentElementKind.line:
      case DocumentElementKind.box:
      case DocumentElementKind.spacer:
        return null;
    }
  };
}
