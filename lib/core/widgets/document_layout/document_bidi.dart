// Unicode 15.1 assigned strong Bidi_Class ranges (L, R and AL).
// Encoded as base-36 gap:lengthMinusOne from previous range end + 1.
// Source: Unicode Character Database, via Python unicodedata 15.1.0.
// Unicode data attribution: https://www.unicode.org/license.txt (Unicode-3.0).
// Unassigned characters and non-strong classes do not select a direction.
// Keep the data static: no network, locale-dependent heuristic or reversal.
import 'dart:ui' show TextDirection;

const _lData =
  '1t:p,6:p,1b:0,a:0,4:0,5:m,1:u,1:cg,2:6,e:1,e:4,9:0,3l:3,2:1,2:3,1:0,6:0,1:2,1:0,1:j,1:2a,1:3v,7:4l,1'
  ':11,2:1c,op:1i,1:0,1:3,8:3,1:2,7:9,2:s,1:1,1:7,2:1,2:l,1:6,1:0,3:3,3:3,6:1,2:1,1:0,8:0,4:1,1:2,4:b,2'
  ':6,1:1,5:0,1:5,4:1,2:l,1:6,1:1,1:1,1:1,4:2,o:3,1:0,7:9,2:2,1:0,c:0,1:8,1:2,1:l,1:6,1:1,1:4,3:3,8:0,1'
  ':1,3:0,f:1,4:a,8:0,8:1,1:7,2:1,2:l,1:6,1:1,1:4,3:1,1:0,6:1,2:1,a:0,4:1,1:2,4:h,b:0,1:5,3:2,1:3,3:1,1'
  ':0,1:1,3:1,3:2,3:b,4:1,1:1,3:2,1:2,3:0,6:0,e:c,e:2,1:7,1:2,1:m,1:f,3:0,3:3,j:2,2:0,2:1,4:9,7:0,7:1,1'
  ':a,1:2,1:m,1:9,1:4,3:7,1:2,1:1,9:1,6:1,1:1,4:9,1:2,e:a,1:2,1:14,2:3,5:2,1:2,1:1,4:d,4:p,2:1,1:h,3:n,'
  '1:8,1:0,2:6,8:2,6:7,6:9,2:2,c:1b,1:1,c:6,8:c,11:1,1:0,1:4,1:n,1:0,1:9,1:1,9:0,2:4,1:0,9:9,2:3,w:n,2:'
  'q,1:0,1:0,5:9,1:z,i:0,5:0,2:4,1d:7,1:5,1:c,11:18,4:0,6:0,2:1,2:o,2:3,3:f,4:c,1:1,2:5,1:e,1:13,1:0,5:'
  '0,2:ag,1:3,2:6,1:0,1:3,2:14,1:3,2:w,1:3,2:6,1:0,1:3,2:e,1:1k,1:3,2:1u,5:s,3:f,g:2d,2:5,3:hq,1:p,5:2g'
  ',7:h,3:0,9:i,2:2,9:h,e:c,1:2,f:1f,2:0,7:7,1:1,b:6,1:0,3:9,12:9,6:2g,7:4,2:x,1:0,5:1x,a:u,4:3,2:2,4:1'
  ',1:5,d:13,2:4,b:17,4:p,6:a,11:m,2:1,3:1j,1:0,9:0,1:1,8:5,d:9,6:9,6:d,2e:1b,1:0,5:0,1:4,1:9,3:q,9:a,3'
  ':v,4:1,2:0,3:1j,1:0,2:2,1:0,3:1,8:1b,8:1,5:e,3:1n,7:16,2:a,b:0,d:0,7:3,1:5,1:2,2:0,5:5b,1s:7p,2:5,2:'
  '11,2:5,2:7,1:0,1:0,1:0,1:u,2:1g,1:6,1:0,3:2,1:6,3:3,2:5,4:c,5:2,1:6,h:0,2q:0,d:0,g:c,2t:0,4:0,2:9,1:'
  '0,3:4,6:0,1:0,1:0,1:3,1:a,2:3,5:4,4:1,g:14,bx:1w,q:0,7a:25,ci:0,9f:73,lc:6c,6:3,3:1,c:11,1:0,5:0,2:1'
  'j,7:1,f:m,9:6,1:6,1:6,1:6,1:6,1:6,1:6,1:6,fa:2,p:8,4:1,1:4,2:4,4:2d,6:2,1:2h,1:3,5:16,1:2l,1:1b,1c:1'
  '8,3:1b,g:r,3:1d,f:b,4:4m,4:2q,2:u,1:533,1s:h3g,1v:8s,3:r,k:1a,h:t,2:27,2:5,16:2t,1:1t,5:1,1:0,1:4,o:'
  'f,1:2,1:3,1:o,2:0,8:7,8:1f,c:1v,a:b,o:c,1:11,8:o,b:1,b:t,6:1b,1:1,4:1,2:f,1:a,4:6,1:o,1:14,6:1,2:1,b'
  ':2,1:7,1:0,2:9,2:v,1:1e,1:0,3:1,2:4,2:0,1:0,o:g,2:7,b:5,2:5,2:5,9:6,1:6,1:1l,6:38,1:1,1:3,3:9,6:8mb,'
  'c:m,4:1c,4:6st,2:2x,12:6,c:4,sp:p,6:p,b:2g,3:5,2:5,2:5,2:2,z:b,1:p,1:i,1:1,1:e,2:d,y:3e,5:0,1:0,4:18'
  ',3:8,25:1,1t:18,3n:s,3:1c,1b:z,9:t,5:11,a:t,1:10,4:d,16:4d,2:9,6:z,4:z,4:13,8:1f,b:b,1:e,1:6,1:1,1:a'
  ',1:e,1:6,1:1,1v:8m,9:l,a:7,o:5,1:15,1:8,1mt:0,1:1h,f:6,o:9,1:1,2:0,c:1c,4:1,2:6,b:0,2:o,7:9,9:z,5:0,'
  '9:h,8:y,1:2,b:1f,9:9,4:1,1:f,1:j,b:h,1:r,3:1,1:0,2:5,1:1,1r:6,1:0,1:3,1:e,1:a,6:1a,1:2,d:9,8:1,1:7,2'
  ':1,2:l,1:6,1:1,1:4,3:2,1:3,2:1,2:2,2:0,6:0,5:6,4c:1j,8:1,3:0,1:k,1:0,1:2,u:1e,6:0,1:3,2:0,2:3,8:9,4m'
  ':1d,6:3,2:0,2:q,10:1e,8:1,1:0,2:3,b:9,12:16,1:0,1:1,6:0,1:1,6:9,1i:q,5:1,4:0,9:m,55:1a,9:0,2:0,2s:2a'
  ',c:7,2:0,2:7,1:1,1:t,1:1,4:0,1:3,1:2,9:9,1y:7,2:15,8:3,1:3,r:0,6:1,2:13,6:1,4:7,9:0,6:1,3:19,d:0,2:8'
  ',d:20,7:9,6u:8,1:11,e:7,a:s,3:v,p:0,7:0,2:0,23:6,1:1,1:11,l:0,9:9,6:5,1:1,1:10,4:1,1:0,1:0,7:9,8m:i,'
  '2:3,9:e,1:z,8:1,1:0,1:m,2e:0,f:k,16:pm,2u:32,1:4,b:5f,218:2q,d:u7,1:5,33t:g6,6nt:fs,7:u,1:9,4:28,1:9'
  ',6:t,7:0,a:1b,7:e,a:9,1:6,1:k,5:i,j4:2i,2t:22,5:1j,b:c,1s:1,1:0,c:1,e:4qf,8:yd,16:8,6w7:3,1:6,1:1,1:'
  '82,f:0,t:2,2:0,e:3,8:az,1s4:2y,5:c,3:8,7:9,2:0,2:0,3ow:37,1o:6t,a:12,2:1p,3:8,g:1,7:t,4:1m,5z:j,c:j,'
  '30:o,3r:2c,1:1y,1:1,2:0,2:1,2:3,1:b,1:0,1:6,1:1s,1:3,2:7,1:6,1:r,1:3,1:4,1:0,3:6,1:9f,2:1e,1:1k,1:1k'
  ',1:1k,1:1k,1:7,1g:e7,1j:3,1e:7,1:d,1:6,vo:u,6:5,79:1p,42:18,a:6,2:9,4:1,8w:t,i:17,4:9,d2:r,4:9,km:6,'
  '1:3,1:1,1:e,1sh:u,1:1l,6:1o,1l:s,d:17,4:8,7:1,2pa:wyn,w:37d,6:65,2:4g1,e:5rk,f:h9,1wi:f1,15u:3t6,5:3'
  '8f,gnrk:1ekd,2:1ekd';
const _rData =
  '14u:0,1:0,2:0,2:0,9:q,4:5,j:0,2:0,1:0,d:1b,y:2,1:2s,f:1,7:1,a:j,1:1,1:t,t:2g,b:0,e:16,9:1,4:0,3:n,4:'
  '0,9:0,3:0,7:e,1:o,5:0,1:a,5:u,h:15,4lh:0,179p:0,1:9,1:c,1:4,1:0,1:1,1:1,1:3g,g:a2,i:1r,2:1h,14:c,37:'
  '4,1:3q,1s3:5,2:0,1:17,1:1,3:0,2:m,1:1z,8:8,1c:i,1:1,5:w,4:p,5:0,1s:1j,4:j,2:1a,f:3,1:2,1:s,a:8,7:8,7'
  ':1r,w:10,6:b,9:1h,a:l,2:q,5:p,7:3,c:6,28:20,1j:1e,d:1e,7:15,9o:15,3:0,2:1,26:13,8:l,b:8,m:h,4:3,12:r'
  ',k:m,16o9:5g,2:8,1c:1v,7:0,4:9,4:1,lt:1v,24:1o,5e:3,1:q,1:1,1:0,2:0,1:9,1:3,1:0,1:0,6:0,4:0,1:0,1:0,'
  '1:2,1:1,1:0,2:0,1:0,1:0,1:0,1:0,1:1,1:0,2:3,1:6,1:3,1:3,1:0,1:9,1:g,5:2,1:4,1:g';

List<(int,int)> _decode(String data) {
  var next=0;
  final result=<(int,int)>[];
  for(final entry in data.split(',')){
    final pair=entry.split(':');
    final start=next+int.parse(pair[0],radix:36);
    final end=start+int.parse(pair[1],radix:36);
    result.add((start,end));
    next=end+1;
  }
  return List.unmodifiable(result);
}
final _left=_decode(_lData);
final _right=_decode(_rData);
bool _contains(List<(int,int)> ranges,int cp) {
  var lo=0, hi=ranges.length;
  while(lo<hi){
    final mid=(lo+hi)~/2;
    final (start,end)=ranges[mid];
    if(cp<start){hi=mid;}
    else if(cp>end){lo=mid+1;}
    else{return true;}
  }
  return false;
}

/// UAX #9 P2-style first strong; ignore isolated runs, numbers and neutrals.
/// Flutter's shaping engine performs actual bidirectional ordering.
TextDirection documentFirstStrongDirection(String text, TextDirection fallback) {
  var isolateDepth=0;
  for(final cp in text.runes){
    if(cp>=0x2066&&cp<=0x2068){isolateDepth++;continue;}
    if(cp==0x2069){if(isolateDepth>0)isolateDepth--;continue;}
    if(isolateDepth!=0)continue;
    if(_contains(_right,cp))return TextDirection.rtl;
    if(_contains(_left,cp))return TextDirection.ltr;
  }
  return fallback;
}
