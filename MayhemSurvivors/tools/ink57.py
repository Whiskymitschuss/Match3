"""Generate the vector lettering and key poses used by the in-game impact renderer."""
from pathlib import Path
out=Path(__file__).resolve().parents[1]/'assets/vfx/flash'
out.mkdir(parents=True,exist_ok=True)
glyphs={
'0':'M1 14L12 1L41 0L49 10L47 54L36 65L9 66L0 56Z M19 15L17 51H29L31 15Z',
'1':'M1 12L19 0H35L32 65H13L15 21L0 27Z',
'2':'M1 10L11 1L42 0L49 8L47 30L17 51L47 48L45 64L0 66L1 41L30 22L31 14H19L18 22L0 26Z',
'3':'M1 1L49 0L48 16L32 29L46 28L49 36L47 55L36 65L7 66L0 59L1 44L18 41L18 51H30L31 39L14 40V31L31 15L1 18Z',
'4':'M2 0L20 1L17 33L28 32L29 14L47 8L46 30L52 29L50 44L45 45L44 65H26L27 46L0 49Z',
'5':'M2 1L49 0L47 15L20 16L19 25L40 22L48 29L47 54L37 65L8 66L0 58L1 45L18 43V51L30 50L31 37L1 39Z',
'6':'M1 15L13 1L49 0L47 14L22 16L19 21L19 27L41 23L49 30L47 54L36 65L8 66L0 56Z M18 39V52H30L31 37Z',
'7':'M0 2L50 0L48 14L23 65L2 66L28 16L0 19Z',
'8':'M2 10L12 1L41 0L49 8L47 26L39 32L48 37L47 55L36 65L9 66L0 57L1 39L10 33L1 28Z M19 14V26L30 25L31 13Z M18 39L17 52L29 51L30 38Z',
'9':'M2 13L13 1L41 0L49 10L47 51L36 64L1 66L3 51L27 50L30 45L30 39L8 42L0 34Z M19 15L18 28L30 26L31 14Z',
'K':'M2 1L20 0L18 25L34 0L55 1L32 32L51 64L30 66L18 41L16 65L0 66Z',
'R':'M2 1L43 0L51 10L48 30L36 38L49 65L28 66L20 42H17L16 65L0 66Z M19 15L18 29L31 25L32 14Z',
'I':'M2 2L21 0L18 65L0 66Z','T':'M1 2L49 0L47 17L32 16L28 65L11 66L13 17L0 19Z',
'!':'M3 2L24 0L16 43L3 45Z M1 50L17 49L16 65L0 66Z',
'B':'M2 1L43 0L50 9L48 25L40 32L49 36L48 56L38 65L0 66Z M19 14V26L31 25L32 13Z M18 39L17 52L30 51L31 38Z',
'O':'M1 14L12 1L41 0L49 10L47 54L36 65L9 66L0 56Z M19 15L17 51H29L31 15Z',
'M':'M2 0H19L30 26L44 0H61L58 65L41 66L43 34L29 53L17 33L16 65L0 66Z',
'S':'M2 11L13 1L48 0L47 15L20 16V23L48 34L46 54L36 65L0 66L1 51L29 50L30 44L1 33Z',
'W':'M0 2L18 0L20 35L33 9L42 10L48 34L54 0L72 1L55 65L38 66L34 43L22 65L5 66Z',
'E':'M2 1L47 0L45 15L20 16L19 26L40 24L39 39H18L17 51L45 49L44 64L0 66Z',
'L':'M2 2L21 0L17 50L41 48L39 64L0 66Z',
'+':'M0 26L14 25L15 9H30L29 24L44 23L43 39L28 40L27 55H13V41L0 42Z',
'-':'M1 26L40 23L38 39L0 42Z'}
def svg(name,w,h,body):
 (out/(name+'.svg')).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">'+body+'</svg>')
def gradient(name,colors):
 return f'<linearGradient id="{name}" x2="0%" y2="100%">'+''.join(f'<stop offset="{offset}%" stop-color="#{c}"/>' for offset,c in zip([0,44,46,100],colors))+'</linearGradient>'
parts=['<defs>',gradient('gold',['fffef2','fff6a1','ffdc03','ff9d00']),gradient('ice',['ffffff','ffffff','eefaff','92dcff']),gradient('red',['fff8cb','ff9d63','ff5940','fa1741']),'</defs>']
for n,d in enumerate(glyphs.values()):
 x=n%8*128+43;y=n//8*112+18
 for row,ink in enumerate(['gold','ice','red']):
  parts.append(f'<g transform="translate({x} {y+row*448}) skewX(-12)" stroke-linejoin="round" fill-rule="evenodd">')
  for dy,c,sw in [(6,'100b1b',14),(0,'140d20',13),(3,['ed3907','225393','9c002e'][row],3)]:
   parts.append(f'<path d="{d}" transform="translate(0 {dy})" fill="#{c}" stroke="#{c}" stroke-width="{sw}"/>')
  parts.append(f'<path d="{d}" fill="url(#{ink})"/></g>')
svg('letters',1024,1344,''.join(parts))
# Three different silhouettes. The long rent along the attack vector stays open on the last beat.
poses=[
'M-87 -4L-17 -12L-11 -29L0 -16L25 -51L15 -12L66 -13L26 0L52 18L13 11L-6 55L-5 17L-41 25L-19 6Z',
'M-141 -6L-33 -12L-61 -45L-16 -23L-6 -62L5 -24L67 -80L32 -21L88 -40L50 -12L143 -18L50 6L84 42L26 21L11 57L0 30L-52 90L-26 20L-81 32L-44 4Z',
'M-119 0L-25 -9L-51 -27L-8 -14L32 -47L18 -16L101 -32L44 -8L135 -14L15 9L39 27L8 15L-35 56L-16 13L-84 18L-29 5Z']
for i,d in enumerate(poses):
 body=''
 for s,c,dy,width in [(1,'150c22',3,10),(1,'ff3912',0,1),(.82,'ffb400',0,1),(.62,'fff15b',0,1),(.47,'ffffef',0,1)]:
  body+=f'<path transform="translate(160 {110+dy}) scale({s})" fill="#{c}" stroke="#{c}" stroke-width="{width}" stroke-linejoin="round" d="{d}"/>'
 svg('strike'+str(i),320,224,body)
svg('brush',480,128,'<path fill="#130d20" d="M56 19L451 3L411 19L475 13L420 35L454 30L392 83L431 82L327 97L396 99L69 118L106 101L10 114L80 78L8 82L79 46L45 44L106 28L4 36Z"/><path fill="#ff421e" d="M46 111L311 97L256 104L405 96L302 112L340 114L24 126L92 116Z"/><path fill="#ffdb04" d="M5 26L255 10L192 22L50 31L93 24Z"/>')
svg('credit',80,84,'<defs>'+gradient('shiny',['ffffff','fffdfd','e4e6f4','a7abc3'])+'</defs><path fill="#161121" d="M20 2H59L78 22V61L58 81H20L1 61V21Z"/><path fill="#79506a" d="M21 7H56L72 24V58L56 75H22L7 58V23Z"/><path fill="url(#shiny)" d="M21 6H56L72 22V52L56 69H22L7 53V22Z"/><path fill="#231635" opacity=".55" d="M25 14H53L64 25V49L53 61H25L15 50V25Z"/><path fill="white" d="M38 17H56L42 33L55 32L28 59L34 41L22 42Z"/><path fill="white" d="M14 5L17 14L30 15L17 19L15 32L11 20L0 18L10 14Z"/>')
