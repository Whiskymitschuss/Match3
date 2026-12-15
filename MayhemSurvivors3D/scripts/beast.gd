extends 'res://scripts/sculpt.gd'
# Local pivots are in model metres. Shared meshes keep the cost per spawn bounded.
var elite=false
var style=''
var width=1.
var eyes_color='#FFD885'
var carapace='#38415A'
var bone='#F0D8AD'
func _init(kind):
	id=kind
	elite=C.is_boss(id)
	role=C.role(id)
	style=role
	if elite:style='axel' if id=='boss' else ['crown','core','dock','forge','bloom','ice','storm','gem','jester','void'][int(id.trim_prefix('boss_'))]
	accent=C.color(id)
	tone=Color(accent).darkened(.34 if elite else .17).to_html(false)
	if style=='axel':tone='#829765'
	if style in ['gem','forge','crown']:width=1.48
	if style in ['jester','void','bloom']:width=.94
	if style in ['arc','heal','hex','leech']:width=.76
	carapace=Color(accent).lerp(Color('#192032'),.77).to_html(false)
	width=1.28 if elite else (1.22 if role in ['slam','shield','roll'] else (.78 if role in ['charge','blink','zigzag','leech'] else .95))
	if style in ['core','storm','void','blink','hex','arc','ice','frost']:eyes_color='#99FFFF'
func build(slot):
	var key='enemy5/'+id+'/'+slot
	if F.meshes.has(key):return F.meshes[key]
	parts=[]
	match slot:
		'body':chest()
		'head':skull()
		'jaw':
			oval(Vector3(0,-.045,-.104),Vector3(.426,.188,.345),tone)
			for s in [-1,1]:
				spike(Vector3(s*.163,-.045,-.216),Vector3(s*.196,.131,-.295),.047,bone)
				spike(Vector3(s*.077,.006,-.244),Vector3(s*.08,.077,-.273),.026,bone)
		'arm':
			oval(Vector3(0,-.132,0),Vector3(.301,.43,.306),tone)
			oval(Vector3(0,-.018,0),Vector3(.398,.28,.39),carapace)
			parts.append(F.tube(Vector3(0,-.078,0),.193,.046,accent))
			if elite or role in ['shield','slam']:
				for x in [-.09,.09]:spike(Vector3(x,.064,0),Vector3(x*1.52,.234,0),.068,STEEL)
		'claw':
			loft([[-.44,.04,.05,-.055],[-.387,.153,.127,-.052],[-.247,.13,.122],[-.108,.163,.15],[.046,.102,.107],[.073,.022,.021]],tone,12)
			parts.append(F.tube(Vector3(0,-.151,0),.169,.167,carapace))
			for y in [-.225,-.072]:parts.append(F.tube(Vector3(0,y,0),.174,.025,STEEL))
			for x in [-.096,0,.096]:
				lock(Vector3(x,-.352,-.071),Vector3(x,-.566,-.091),Vector3(x,-.523,-.23),.055,bone)
		'thigh':
			oval(Vector3(0,-.124,0),Vector3(.297,.428,.334),carapace)
			parts.append(F.tube(Vector3(0,-.165,0),.162,.054,STRAP))
		'foot':
			oval(Vector3(0,-.105,.016),Vector3(.243,.375,.264),tone)
			oval(Vector3(0,-.262,-.063),Vector3(.313,.207,.414),DARK)
			oval(Vector3(0,-.016,-.078),Vector3(.248,.224,.151),STEEL)
			for x in [-.084,0,.084]:spike(Vector3(x,-.268,-.183),Vector3(x*1.19,-.348,-.329),.064,bone)
		'tool':tool_mesh()
	return F.compile_parts(key,parts)
func spike(a,b,r,color):
	parts.append(F.tube((a+b)*.5,r,a.distance_to(b),color,0,Basis(Quaternion(Vector3.UP,a.direction_to(b))).get_euler()))
func disc(pos,r,h,color,energy=0.):
	parts.append(F.tube(pos,r,h,color,-1,Vector3(PI/2,0,0),energy))
func halo(pos,r,color):
	parts.append(F.ring(pos,r*.79,r,color,Vector3(PI/2,0,0)))
func chest():
	loft([[-.141,.07,.07],[-.09,.25,.191],[.08,.246,.197],[.26,.289,.215],[.43,.373,.268],[.554,.367,.216],[.63,.196,.158],[.65,.098,.101]],tone)
	parts.append(F.tube(Vector3.UP*.054,.259,.095,STRAP))
	for side in [-1,1]:
		oval(Vector3(side*.159,.419,-.144),Vector3(.389,.322,.281),carapace)
		seam(Vector3(side*.27,.562,-.111),Vector3(side*.064,.135,-.211),.04,DARK)
		parts.append(F.box(Vector3(side*.188,.056,-.174),Vector3(.111,.145,.111),DARK))
	for k in range(3):parts.append(F.box(Vector3(0,.162+.055*k,-.223),Vector3(.2,.039,.045),STEEL))
	if style=='bloom':
		for side in [-1,1]:
			for i in range(4):lock(Vector3(.159*side,.283,.079),Vector3(.327*side,.327,.134),Vector3(side*(.4+i*.047),-.325+.086*i,.227-i*.153),.143,accent if i%2 else '#892B67')
	if style=='gem':
		for side in [-1,1]:
			for j in range(3):spike(Vector3(side*.302,.43,.031),Vector3(side*(.461+.125*j),1.01-.067*j,.184),.153,accent if j!=1 else STEEL)
	if style in ['core','explode','spit','forge','burst','storm','arc','fan']:
		disc(Vector3(0,.391,-.264),.209,.106,INK)
		halo(Vector3(0,.391,-.332),.213,STEEL)
		disc(Vector3(0,.391,-.342),.149,.021,accent,.91)
		for j in [-1,0,1]:parts.append(F.box(Vector3(j*.082,.391,-.36),Vector3(.023,.274,.021),carapace))
	if style in ['core','forge','burst','mortar','axel']:
		for side in [-1,1]:
			var loc=Vector3(side*.286,.442,.222)
			parts.append(F.tube(loc,.134,.782,DARK))
			for y in [-.296,.196,.374]:parts.append(F.tube(loc+Vector3.UP*y,.146,.052,STEEL))
			parts.append(F.tube(loc+Vector3.UP*.395,.092,.032,accent,-1,Vector3.ZERO,.71))
	if style in ['storm','arc','fan','leech']:
		for s in [-1,1]:
			for j in range(4):
				var root_pos=Vector3(.21*s,.53,.105)
				var end=Vector3((1.04-.077*j)*s,.937-.21*j,.264)
				lock(root_pos,root_pos+Vector3(.46*s,.35,.08),end,.144,accent if j%2 else carapace)
	if style in ['roll','shield','crown','dock']:
		oval(Vector3(0,.334,.222),Vector3(.808,.723,.353),carapace)
		for x in [-.167,0,.167]:spike(Vector3(x,.437,.339),Vector3(x*1.51,.607,.592),.092,STEEL)
	if style in ['heal','axel']:
		for sz in [Vector3(.258,.089,.059),Vector3(.087,.268,.062)]:parts.append(F.box(Vector3(0,.428,-.296),sz,'#AAFFD8' if style=='heal' else '#E29638'))
	if style in ['blink','hex','summon','void','jester']:
		loft([[-.28,.383,.262],[.071,.269,.23],[.121,.24,.209]],carapace)
		parts.append(F.ring(Vector3(0,.587,0),.172,.427,accent))
func skull():
	if style in ['axel','jester','heal']:
		loft([[-.141,.089,.111,-.051],[-.103,.174,.159,-.037],[.041,.214,.19],[.177,.208,.182],[.245,.126,.136],[.255,.002,.003]],tone)
		for side in [-1,1]:
			var x=side*.088
			oval(Vector3(x,.071,-.164),Vector3(.171,.104,.085),INK)
			disc(Vector3(x,.066,-.203),.034,.022,'#FF8635' if style=='axel' else eyes_color,.8)
			seam(Vector3(side*.022,.095,-.194),Vector3(side*.171,.153,-.118),.033,carapace)
			oval(Vector3(side*.208,.005,0),Vector3(.079,.141,.064),tone)
		oval(Vector3(0,.002,-.192),Vector3(.096,.142,.106),tone)
		parts.append(F.box(Vector3(0,-.074,-.193),Vector3(.217,.068,.044),INK))
		for k in range(-2,3):parts.append(F.box(Vector3(.041*k,-.058,-.217),Vector3(.034,.034,.014),bone))
		if style=='axel':
			for i in range(-3,4):
				lock(Vector3(.052*i,-.041,-.165),Vector3(.055*i,-.188,-.196),Vector3(.039*i,-.237+abs(i)*.027,-.17),.053,'#49362D')
			for j in range(3):seam(Vector3(.116+j*.019,.016,-.182),Vector3(.146+j*.019,-.034,-.163),.008,'#663A3A')
		elif style=='heal':
			oval(Vector3.UP*.205,Vector3(.551,.143,.454),'#D6E4DC')
			parts.append(F.box(Vector3(0,.221,-.205),Vector3(.128,.067,.028),accent))
	elif style in ['forge','storm','gem','core','fan','roll','explode','snipe','shield']:
		parts.append(F.box(Vector3(0,.067,0),Vector3(.501,.44,.394),carapace))
		for side in [-1,1]:
			parts.append(F.box(Vector3(side*.248,.063,0),Vector3(.092,.34,.34),STEEL))
		if style=='forge':
			parts.append(F.box(Vector3(0,.031,-.209),Vector3(.461,.287,.04),'#FF7523',Vector3.ZERO,1.1))
			for j in range(-2,3):parts.append(F.box(Vector3(.084*j,.031,-.239),Vector3(.05,.301,.046),DARK))
			for side in [-1,1]:spike(Vector3(.204*side,.19,0),Vector3(.482*side,.47,.02),.113,STEEL)
		elif style in ['storm','gem']:
			parts.append(F.box(Vector3(0,.089,-.208),Vector3(.424,.076,.033),eyes_color,Vector3.ZERO,1.))
			for side in [-1,1]:
				spike(Vector3(side*.15,-.021,-.207),Vector3(side*.205,-.265,-.24),.108,accent)
		elif style in ['shield','roll']:
			for side in [-1,1]:disc(Vector3(.119*side,.101,-.211),.068,.064,accent,.71)
			halo(Vector3(0,-.054,-.215),.082,STEEL)
	elif style in ['bloom','void','hex','summon','blink','leech']:
		oval(Vector3(0,.065,.027),Vector3(.517,.561,.405),carapace)
		oval(Vector3(0,.054,-.079),Vector3(.431,.455,.299),INK)
		if style in ['bloom','leech']:
			for j in range(11):
				var u=Vector3(sin(TAU*j/11),cos(TAU*j/11),0)
				spike(Vector3(0,.045,-.168)+u*.179,Vector3(0,.045,-.32)+u*.074,.052,bone)
			disc(Vector3(0,.044,-.243),.067,.038,'#FF4F87',.9)
		else:
			halo(Vector3(0,.065,-.208),.15,accent)
			disc(Vector3(0,.065,-.236),.073,.022,eyes_color,1.)
			parts.append(F.box(Vector3(0,.065,-.253),Vector3(.028,.116,.016),INK))
	else:
		loft([[-.147,.082,.08],[-.106,.201,.147,-.046],[.012,.259,.217,-.027],[.145,.269,.219],[.239,.211,.177],[.289,.071,.084],[.295,.012,.02]],tone)
		oval(Vector3(0,-.069,-.186),Vector3(.386,.182,.29),INK)
		oval(Vector3(0,.012,-.196),Vector3(.381,.162,.291),tone)
		for s in [-1,1]:
			oval(Vector3(s*.078,.013,-.332),Vector3(.058,.034,.023),INK)
			oval(Vector3(s*.114,.109,-.202),Vector3(.201,.138,.105),INK)
			disc(Vector3(s*.107,.098,-.257),.045,.019,eyes_color,1.3)
			disc(Vector3(s*.105,.1,-.27),.017,.01,INK)
			seam(Vector3(s*.028,.13,-.252),Vector3(s*.215,.203,-.166),.043,carapace)
			spike(Vector3(s*.181,.084,0),Vector3(s*.436,.268,.052),.093,tone)
			spike(Vector3(s*.107,-.026,-.283),Vector3(s*.101,-.111,-.308),.036,bone)
	match style:
		'dock':
			parts.append(F.tube(Vector3.UP*.243,.307,.157,DARK,.351))
			parts.append(F.tube(Vector3.UP*.228,.307,.041,'#CC9D43'))
			oval(Vector3(0,.187,-.264),Vector3(.541,.051,.23),INK)
			for j in range(-2,3):lock(Vector3(j*.081,-.077,-.201),Vector3(j*.088,-.412,-.384),Vector3(j*.127,-.347,-.487),.068,carapace)
		'crown':
			parts.append(F.tube(Vector3.UP*.219,.291,.109,'#C77A28'))
			for j in range(7):
				var off=Vector3(sin(TAU*j/7),0,cos(TAU*j/7))
				spike(Vector3.UP*.253+off*.234,Vector3.UP*(.524 if j%2 else .423)+off*.323,.113,'#FFCF62')
		'bloom':
			for i in range(12):
				var dir=Vector3(sin(i*PI/6),cos(i*PI/6),0)
				lock(Vector3(0,.124,.084),dir*.443+Vector3(0,.129,.312),dir*.613+Vector3(0,.108,-.023),.154,accent if i%2 else '#C53472')
		'ice','gem','frost','arc','storm':
			for j in range(-3,4):
				spike(Vector3(j*.066,.211,.03),Vector3(j*.163,.702-abs(j)*.093,.165),.114,accent if j%2 else '#C2F6FB')
		'void','summon','hex','blink':
			halo(Vector3(0,.164,.174),.435,accent)
			disc(Vector3(0,.209,-.199),.056,.035,accent,.9)
		'jester':
			for s in [-1,1]:
				lock(Vector3(0,.227,.011),Vector3(s*.352,.842,0),Vector3(s*.461,.29,-.026),.178,accent if s==1 else '#923BF2')
				oval(Vector3(s*.461,.29,-.026),Vector3.ONE*.121,'#FFD364')
			oval(Vector3(0,.029,-.332),Vector3.ONE*.136,'#F13061')
		'axel','mortar','hook','burst':
			oval(Vector3(0,.248,.01),Vector3(.6,.286,.56),'#DA8235')
			parts.append(F.box(Vector3(0,.21,-.162),Vector3(.58,.051,.365),DARK))
			disc(Vector3(0,.296,-.246),.078,.063,STEEL)
			disc(Vector3(0,.296,-.282),.054,.018,eyes_color,.84)
		'core','fan','snipe','spit','explode':
			parts.append(F.box(Vector3(0,.115,-.208),Vector3(.508,.161,.156),DARK))
			disc(Vector3(0,.124,-.296),.104,.061,STEEL)
			disc(Vector3(0,.124,-.334),.078,.031,accent,.93)
		_:
			for i in range(5):
				var p=Vector3(0,.233,-.141+i*.073)
				spike(p,p+Vector3(0,.13+.075*sin(i*.81),.128),.076,accent)
func tool_mesh():
	match style:
		'axel':
			parts.append(F.box(Vector3.ZERO,Vector3(.29,.446,.238),'#DD8831'))
			for side in [-1,1]:seam(Vector3(side*.105,.173,0),Vector3(side*.105,-.188,0),.037,STEEL)
			for y in [-.194,.118]:parts.append(F.tube(Vector3.UP*y,.195,.057,DARK))
			spike(Vector3.DOWN*.195,Vector3.DOWN*.723,.098,STEEL)
		'dock','hook':
			seam(Vector3.UP*.44,Vector3.DOWN*.51,.058,STEEL)
			halo(Vector3.UP*.452,.139,STEEL)
			for s in [-1,1]:lock(Vector3.DOWN*.49,Vector3(s*.43,-.44,0),Vector3(s*.38,-.146,0),.085,STEEL)
		'shield':
			disc(Vector3.ZERO,.428,.121,carapace)
			halo(Vector3(0,0,-.073),.439,STEEL)
			disc(Vector3(0,0,-.111),.144,.104,accent)
		_:
			seam(Vector3.UP*.68,Vector3.DOWN*.47,.041,STRAP)
			halo(Vector3.UP*.671,.148,STEEL)
			disc(Vector3.UP*.671,.083,.086,accent,.85)
