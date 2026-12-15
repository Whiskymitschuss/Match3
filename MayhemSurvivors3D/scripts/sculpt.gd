extends RefCounted
# Cross sections are [height, half width, half depth, depth offset].
# Models face -Z. The same loft follows a curved spine for swept hair locks.
const F=preload('res://scripts/mesh_factory.gd')
const C=preload('res://scripts/catalog.gd')
const DARK='#202534'
const INK='#111622'
const STEEL='#8996A4'
const STRAP='#67493A'
var id:String
var role:String
var tone:String
var hair:String
var accent:String
var bulk:float
var parts=[]
func _init(kind):
	id=kind
	role=C.role(id)
	var h=C.hero(id)
	tone=h.skin
	hair=h.hair
	accent=C.color(id)
	bulk=1.21 if id in ['bruiser','steelfist','rook','echo'] else (1.07 if id in ['volt','rivet','cinder'] else 1.)
func make(piece:String):
	var key='anatomy/'+id+'/'+piece
	if F.meshes.has(key):return F.meshes[key]
	parts=[]
	match piece:
		'head':face()
		'eyes':eyes()
		'flare':
			oval(Vector3.ZERO,Vector3(.171,.171,.36),'#F1FFF4')
			for j in range(6):
				var u=Vector3(cos(j*PI/3),sin(j*PI/3),0)
				seam(u*.028,u*.143+Vector3(0,0,-.17),.014,accent)
		'hair':locks()
		'tail':ponytail()
		'torso':torso()
		'arm','forearm','thigh','shin','boot','hand':limb(piece)
		'gear':gear()
		'offhand':offhand()
	return F.compile_parts(key,parts)
func oval(pos,size,color,rot=Vector3.ZERO):
	var part=F.ball(pos,size,color,rot)
	part.mesh.radial_segments=12
	part.mesh.rings=6
	parts.append(part)
func seam(a,b,r,color):
	var part=F.segment(a,b,r,color)
	part.mesh.radial_segments=8
	parts.append(part)
func loft(rows,color,n=18):
	var centers=[]
	var widths=[]
	for row in rows:
		centers.append(Vector3(0,row[0],row[3] if row.size()>3 else 0))
		widths.append(Vector2(row[1],row[2]))
	sweep(centers,widths,color,n)
func sweep(path,widths,color,n):
	var tool=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var axis=Vector3.RIGHT
	var last=[]
	for j in range(path.size()):
		var tangent=(path[mini(j+1,path.size()-1)]-path[maxi(0,j-1)]).normalized()
		if absf(axis.dot(tangent))>.97:axis=Vector3.FORWARD
		var cross_axis=axis.cross(tangent).normalized()
		axis=tangent.cross(cross_axis)
		var ring=[]
		for k in range(n):
			var a=k*TAU/n
			ring.append(path[j]+axis*cos(a)*widths[j].x+cross_axis*sin(a)*widths[j].y)
		if j>0:
			for k in range(n):
				var u=(k+1)%n
				for v in [last[k],last[u],ring[k],ring[k],last[u],ring[u]]:
					tool.set_uv(Vector2.ZERO)
					tool.add_vertex(v)
		last=ring
	tool.generate_normals()
	tool.index()
	parts.append({'mesh':tool.commit(),'at':Vector3.ZERO,'rotation':Vector3.ZERO,'color':color,'glow':0.})
func lock(a,b,c,r,color):
	var path=[]
	var widths=[]
	for j in range(7):
		var t=j/6.
		path.append(a.bezier_interpolate(a.lerp(b,.68),b,c,t))
		widths.append(Vector2(1,.68)*r*[.38,.88,1.,.91,.73,.45,.012][j])
	sweep(path,widths,color,7)
func face():
	var shade=Color(tone).darkened(.25).to_html(false)
	loft([[-.17,.006,.02,-.067],[-.154,.062,.078,-.056],[-.122,.096,.095,-.038],[-.068,.124,.119,-.018],[-.028,.137,.139,-.006],[.024,.137,.143],[.094,.126,.136,.01],[.148,.09,.106,.017],[.18,.003,.008,.02]],tone,26)
	loft([[-.066,.007,.013,-.142],[-.057,.025,.023,-.145],[-.044,.021,.029,-.148],[.022,.012,.013,-.135]],tone,12)
	oval(Vector3(0,-.093,-.139),Vector3(.085,.013,.012),'#753D40')
	oval(Vector3(0,-.102,-.136),Vector3(.061,.012,.012),shade)
	for s in [-1,1]:
		var x=s*.059
		oval(Vector3(s*.133,-.031,0),Vector3(.047,.088,.045),tone)
		oval(Vector3(s*.145,-.027,-.014),Vector3(.022,.052,.022),shade)
		seam(Vector3(s*.024,.022,-.145),Vector3(s*.093,.039,-.115),.009,Color(hair).darkened(.43).to_html(false))
		seam(Vector3(s*.081,.005,-.137),Vector3(s*.106,.015,-.111),.005,INK)
		oval(Vector3(s*.144,-.071,-.011),Vector3(.018,.021,.017),accent)
		if id=='twinkle':
			parts.append(F.ring(Vector3(x,-.006,-.165),.052,.057,STEEL,Vector3(PI/2,0,0)))
		if id in ['sparky','echo','volt']:
			parts.append(F.tube(Vector3(s*.151,-.015,.009),.065,.044,DARK,-1,Vector3(0,0,PI/2)))
			parts.append(F.tube(Vector3(s*.175,-.015,.009),.039,.009,accent,-1,Vector3(0,0,PI/2),.32))
	if id in ['bruiser','steelfist','rivet']:
		loft([[-.195,.012,.025,-.068],[-.162,.082,.092,-.058],[-.121,.11,.119,-.025],[-.107,.11,.102,-.024]],hair)
		for s in [-1,1]:
			lock(Vector3(0,-.079,-.149),Vector3(s*.075,-.077,-.141),Vector3(s*.086,-.14,-.098),.021,hair)
	if id in ['shade','viper','rook']:
		loft([[-.177,.033,.062,-.069],[-.123,.125,.129,-.034],[-.064,.148,.166,-.015],[-.04,.144,.158,-.014]],DARK)
		for i in range(-2,3):seam(Vector3(i*.016,-.072,-.182),Vector3(i*.013,-.12,-.164),.004,accent)
	if id in ['steelfist','kicksy','rivet']:
		parts.append(F.tube(Vector3(0,.137,.003),.175,.134,INK if id!='rivet' else '#E6A53D',.133))
		oval(Vector3(0,.079,-.131),Vector3(.306,.029,.22),DARK)
		parts.append(F.box(Vector3(0,.135,-.161),Vector3(.073,.046,.014),accent))
	if id=='twinkle':
		seam(Vector3(-.013,-.012,-.165),Vector3(.013,-.012,-.165),.005,STEEL)
	if id=='rook':
		loft([[.028,.168,.17],[.13,.176,.194],[.21,.117,.13],[.225,.015,.022]],STEEL)
		for s in [-1,1]:parts.append(F.box(Vector3(s*.141,-.013,-.089),Vector3(.052,.15,.127),DARK))
	if id=='sparky':
		for s in [-1,1]:
			parts.append(F.ring(Vector3(s*.071,.108,-.123),.047,.063,INK,Vector3(1.09,0,0)))
			oval(Vector3(s*.071,.107,-.125),Vector3(.096,.084,.061),'#189BAF')
func locks():
	var light=Color(hair).lightened(.15).to_html(false)
	var dark=Color(hair).darkened(.32).to_html(false)
	var cap=id in ['steelfist','kicksy','rivet']
	var crop=id in ['steelfist','rivet','bruiser','echo','rook','volt']
	if not cap:oval(Vector3(0,.095,.037),Vector3(.306,.213,.302),dark)
	oval(Vector3(0,.016,.099),Vector3(.274,.289,.179),hair)
	for i in range(18):
		var a=i*TAU/18
		var radial=Vector3(cos(a),0,sin(a))
		if cap and radial.z<-.4:continue
		if id=='sparky' and radial.z<-.62:continue
		var tip=radial*.154+Vector3(0,.043+.018*cos(5*a),.022)
		if radial.z>-.42:tip.y=-.068 if crop else -.157
		if id in ['cinder','volt']:tip.y=.226+.077*sin(4*a);tip.z+=.116
		if id in ['twinkle','nyx','frosty','nova'] and radial.z>-.38:
			tip=Vector3(radial.x*.203,-.494+.082*sin(a*8),.264+radial.z*.117)
		var mid=radial*.228+Vector3(0,.133,.036)
		if tip.y<-.3:mid.y=-.078;mid.z+=.109
		if cap:
			mid.y=.048
			mid.x*=.8
			mid.z*=.81
		lock(Vector3(.021,.112 if cap else .179,.038),mid,tip,.059 if not crop else .04,[hair,hair,dark,light][i%4])
	if id in ['kicksy','sparky','shade','viper']:
		var tie=Vector3(0,.081 if cap else .143,.178)
		oval(tie,Vector3(.132,.126,.145),INK)
func ponytail():
	var light=Color(hair).lightened(.15).to_html(false)
	var dark=Color(hair).darkened(.32).to_html(false)
	var tie=Vector3(0,.081 if id=='kicksy' else .143,.178)
	for i in range(16):
		var off=Vector3(cos(i*2.4),sin(i*2.4),0)
		var end=Vector3(.058,-.253+.04*cos(i*4.),.437)+off*.079
		lock(Vector3.ZERO,Vector3(0,.26,.437)+off*.156-tie,end-tie,.055,[dark,hair,light,hair][i%4])
func torso():
	loft([[-.13,.061,.064],[-.082,.175,.132],[.01,.192,.14],[.117,.148,.115],[.23,.154,.123],[.357,.202,.152,-.012],[.445,.228,.151,-.017],[.511,.233,.123],[.565,.131,.091],[.57,.026,.031]],DARK)
	loft([[.519,.094,.077],[.66,.074,.072],[.69,.062,.062]],tone)
	loft([[.018,.199,.15],[.096,.18,.142]],STRAP)
	parts.append(F.box(Vector3(0,.055,-.15),Vector3(.115,.073,.028),STEEL))
	loft([[.304,.193,.144,-.018],[.41,.222,.168,-.019],[.494,.234,.134,-.014],[.529,.139,.11]],Color(accent).darkened(.43).to_html(false))
	for s in [-1,1]:
		seam(Vector3(.151*s,.517,-.103),Vector3(.098*s,.304,-.153),.026,INK)
		parts.append(F.box(Vector3(s*.154,.05,-.103),Vector3(.097,.128,.093),STRAP))
		parts.append(F.box(Vector3(s*.154,.078,-.15),Vector3(.1,.042,.015),STEEL))
		oval(Vector3(s*.221,.458,.0),Vector3(.165,.173,.212),INK)
		seam(Vector3(s*.125,.53,.094),Vector3(s*.113,.122,.113),.023,STRAP)
		if id in ['twinkle','cinder','viper','volt','frosty']:
			parts.append(F.tube(Vector3(s*.07,.331,.181),.057,.342,STEEL))
			parts.append(F.tube(Vector3(s*.07,.331,.181),.06,.233,accent))
	for j in range(3):
		parts.append(F.box(Vector3(0,.161+.052*j,-.124),Vector3(.227,.044,.042),'#394251'))
	parts.append(F.box(Vector3(0,.342,.143),Vector3(.197,.266,.093),INK))
	for j in range(3):parts.append(F.box(Vector3(0,.29+.053*j,.192),Vector3(.129,.017,.013),accent))
	seam(Vector3(0,.325,-.18),Vector3(0,.482,-.17),.014,accent)
	if id in ['frosty','nova','viper','echo','rivet','volt','cinder','twinkle']:
		var vest={'frosty':'#96C4D7','nova':'#DED9C4','viper':'#32412D','echo':'#343239','rivet':'#855E37','volt':'#1C4050','cinder':'#752E26','twinkle':'#322435'}[id]
		loft([[.104,.171,.139],[.273,.189,.151],[.365,.218,.173,-.019],[.451,.23,.166,-.018],[.501,.211,.131]],vest)
		for s in [-1,1]:
			seam(Vector3(s*.128,.491,-.124),Vector3(s*.103,.344,-.173),.021,STRAP)
			seam(Vector3(s*.103,.344,-.173),Vector3(s*.134,.111,-.093),.017,INK)
		seam(Vector3(0,.122,-.143),Vector3(0,.35,-.197),.009,accent)
	if id in ['twinkle','nyx','kicksy']:
		for k in range(3):
			parts.append(F.tube(Vector3(.193,.054,.072*(k-1)),.029,.171,accent))
			parts.append(F.tube(Vector3(.193,.155,.072*(k-1)),.023,.041,STEEL))
	if id in ['volt','echo','cinder']:
		for s in [-1,1]:
			for k in range(3):parts.append(F.box(Vector3(s*.221,.49+k*.025,0),Vector3(.19,.035,.231-.027*k),accent if k==1 else INK))
	if id=='kicksy':
		loft([[.086,.199,.158],[.263,.187,.144],[.399,.216,.159],[.479,.225,.124]],'#AF2037')
		for side in [-1,1]:seam(Vector3(side*.064,.52,-.126),Vector3(side*.058,.352,-.197),.009,'#FFEDDF')
	if id in ['bruiser','steelfist','rook']:
		for side in [-1,1]:
			oval(Vector3(side*.225,.496,0),Vector3(.21,.174,.259),STEEL if id!='steelfist' else DARK)
			for j in range(3):oval(Vector3(side*(.168+.052*j),.498,-.123),Vector3.ONE*.029,accent)
			if id=='bruiser':
				for j in range(2):parts.append(F.tube(Vector3(side*(.218+j*.069),.59,0),.041,.121,STEEL,0))
		if id=='steelfist':
			parts.append(F.tube(Vector3(.143,.153,-.139),.064,.043,'#D6A552',-1,Vector3(PI/2,0,0)))
			parts.append(F.tube(Vector3(.143,.153,-.162),.049,.011,'#FAF4D6',-1,Vector3(PI/2,0,0)))
			seam(Vector3(.143,.153,-.17),Vector3(.166,.174,-.17),.006,INK)
	if id in ['nyx','shade']:
		parts.append(F.box(Vector3(0,.157,.246),Vector3(.368,.769,.038),Color(accent).darkened(.56).to_html(false),Vector3(-.26,0,0)))
	if id=='nova':
		for sz in [Vector3(.085,.028,.021),Vector3(.028,.085,.022)]:parts.append(F.box(Vector3(-.128,.441,-.164),sz,'#FAF2DF'))
	if id in ['kicksy','shade','nyx','frosty']:
		parts.append(F.ring(Vector3(0,.541,.026),.089,.209,accent))
func limb(piece):
	var pants={'steelfist':'#5C4E44','kicksy':'#322533','twinkle':'#272132','bruiser':'#443830','frosty':'#586E93','viper':'#344739','rivet':'#574D3A','nova':'#645771','shade':'#282239'}.get(id,'#354052')
	match piece:
		'arm':
			loft([[-.325,.051,.056],[-.24,.073,.074],[-.176,.087,.085],[-.081,.084,.08],[.012,.077,.081],[.06,.025,.023]],tone)
			loft([[-.127,.094,.098],[-.068,.113,.113],[.032,.105,.104],[.091,.056,.053],[.094,.008,.008]],DARK)
			parts.append(F.tube(Vector3(0,-.096,0),.112,.029,accent))
		'forearm':
			loft([[-.291,.048,.045],[-.161,.067,.067],[-.072,.081,.081],[.01,.064,.06],[.045,.019,.019]],tone)
			parts.append(F.tube(Vector3(0,-.194,0),.065,.154,DARK,.08))
			parts.append(F.tube(Vector3(0,-.244,0),.07,.024,STEEL))
		'hand':
			oval(Vector3.ZERO,Vector3(.135,.151,.117),DARK)
			for i in range(4):oval(Vector3(.019,.046-.031*i,-.041),Vector3(.098,.034,.057),STRAP)
			oval(Vector3(-.052,.018,-.015),Vector3(.043,.091,.065),DARK)
		'thigh':
			loft([[-.448,.065,.067],[-.357,.081,.096],[-.21,.1,.118,-.019],[-.066,.106,.126],[.02,.087,.104],[.072,.029,.044]],pants)
			parts.append(F.tube(Vector3(0,-.194,-.018),.128,.053,STRAP))
			if id in ['kicksy','sparky','echo']:
				for s in [-1,1]:seam(Vector3(s*.096,-.086,-.072),Vector3(s*.077,-.349,-.042),.011,accent)
			if id in ['bruiser','steelfist','rivet','rook']:
				parts.append(F.box(Vector3(0,-.218,-.133),Vector3(.143,.132,.066),STRAP))
				parts.append(F.box(Vector3(0,-.186,-.17),Vector3(.149,.061,.021),DARK))
		'shin':
			loft([[-.423,.05,.052],[-.303,.059,.068],[-.171,.079,.102,.016],[-.062,.076,.085],[.017,.072,.077],[.06,.034,.036]],INK)
			oval(Vector3(0,0,-.059),Vector3(.157,.187,.105),'#505967')
			parts.append(F.tube(Vector3(0,-.226,.008),.097,.034,accent))
		'boot':
			loft([[-.098,.088,.163,-.067],[-.065,.093,.173,-.067],[-.024,.091,.173,-.066],[.028,.074,.108,-.024],[.092,.075,.078]],DARK)
			parts.append(F.box(Vector3(0,-.098,-.065),Vector3(.174,.045,.321),INK))
			for j in range(5):parts.append(F.box(Vector3(0,-.116,.054-.061*j),Vector3(.177,.018,.034),'#343C48'))
			for j in range(3):seam(Vector3(-.059,.024-j*.015,-.12-j*.025),Vector3(.059,.024-j*.015,-.12-j*.025),.008,STEEL)
func gear():
	if role in ['hammer','mop','lance','tools']:
		var length_up={'hammer':.68,'mop':.92,'tools':.44,'lance':1.16}[role]
		seam(Vector3(0,-.224,0),Vector3.UP*length_up,.033,STEEL)
		for j in range(7):parts.append(F.tube(Vector3.UP*(j*.041-.116),.041,.033,INK))
		var end=Vector3.UP*length_up
		match role:
			'hammer':
				parts.append(F.box(end,Vector3(.269,.286,.477),DARK))
				for s in [-1,1]:
					parts.append(F.box(end+Vector3(0,0,.222*s),Vector3(.31,.329,.074),STEEL))
					parts.append(F.box(end+Vector3(0,0,.152*s),Vector3(.277,.292,.039),accent))
			'lance':
				parts.append(F.tube(end,.094,.418,STEEL,0))
				parts.append(F.ring(end-Vector3.UP*.163,.039,.109,accent))
			'mop':
				parts.append(F.tube(end,.133,.154,accent))
				for j in range(26):
					var a=Vector3(sin(j*2.4),0,cos(j*2.4))
					lock(end+a*.083,end+a*.205+Vector3.UP*.153,end+a*.191-Vector3.UP*(.206+.086*cos(j*2.7)),.052,'#E6E0F6' if j%3 else '#AF92CD')
			'tools':
				for s in [-1,1]:
					seam(end, end+Vector3(s*.121,.096,0),.047,STEEL)
					seam(end+Vector3(s*.121,.096,0),end+Vector3(s*.092,.211,0),.043,STEEL)
	elif role in ['orbit','chakram']:
		parts.append(F.ring(Vector3(0,.204,0),.166,.239,STEEL,Vector3(0,0,PI/2)))
		for j in range(8):
			var a=j*PI/4
			parts.append(F.tube(Vector3(0,.204+.252*cos(a),.252*sin(a)),.044,.151,accent,0,Vector3(a+.6,0,0)))
	elif role=='bomb':
		oval(Vector3(0,.178,0),Vector3.ONE*.341,INK)
		parts.append(F.ring(Vector3.UP*.178,.154,.181,accent))
		parts.append(F.tube(Vector3.UP*.344,.057,.063,STEEL))
		lock(Vector3.UP*.36,Vector3.UP*.49,Vector3(.123,.44,0),.017,accent)
	else:
		var rot=Vector3(PI/2,0,0)
		parts.append(F.box(Vector3(0,.105,-.142),Vector3(.213,.18,.489),DARK))
		parts.append(F.box(Vector3(0,.006,-.03),Vector3(.076,.199,.092),INK))
		parts.append(F.box(Vector3(0,.095,.154),Vector3(.145,.13,.159),STEEL))
		parts.append(F.box(Vector3(0,.014,-.261),Vector3(.108,.116,.147),INK))
		for s in [-1,1]:
			parts.append(F.box(Vector3(s*.104,.122,-.126),Vector3(.023,.096,.337),Color(accent).darkened(.22).to_html(false)))
			for j in range(5):parts.append(F.box(Vector3(.121*s,.123,-.246+j*.043),Vector3(.021,.071,.02),INK,Vector3(.36,0,0)))
		if role=='rivetgun':
			parts.append(F.box(Vector3(0,.219,-.173),Vector3(.138,.117,.346),STRAP))
			for j in range(5):seam(Vector3(-.08,.219,-.296+.06*j),Vector3(.08,.219,-.296+.06*j),.018,STEEL)
		if role=='venom':
			for s in [-1,1]:lock(Vector3(s*.081,.154,-.292),Vector3(s*.18,.198,-.501),Vector3(s*.074,.144,-.687),.043,accent)
		if role=='arc':
			for s in [-1,1]:parts.append(F.box(Vector3(s*.14,.151,-.324),Vector3(.042,.153,.433),'#E8DABB',Vector3(-.26,0,0)))
		if role=='cryo':
			for j in range(4):parts.append(F.tube(Vector3(0,.229,-.118-j*.062),.041,.182,accent,0,Vector3(.36,0,0)))
		for j in range(3 if role=='splitgun' else 1):
			var x=(j-1)*.113 if role=='splitgun' else 0.
			var rad=.058 if role=='splitgun' else .103
			parts.append(F.tube(Vector3(x,.104,-.46),rad,.28,INK,-1,rot))
			for z in [-.389,-.51,-.588]:parts.append(F.tube(Vector3(x,.104,z),rad*1.1,.033,STEEL,-1,rot))
			parts.append(F.tube(Vector3(x,.104,-.609),rad*.88,.029,DARK,-1,rot))
			parts.append(F.ring(Vector3(x,.104,-.623),rad*.53,rad*.81,accent,rot,.92))
			parts.append(F.tube(Vector3(x,.104,-.624),rad*.28,.012,accent,-1,rot,1.3))
		match role:
			'tesla','cryo','arc':
				for j in range(4):parts.append(F.ring(Vector3(0,.104,-.36-j*.062),.108,.163-j*.012,accent,rot,.54))
			'venom','flamer','rivetgun':
				parts.append(F.tube(Vector3(.128,.047,-.14),.075,.24,accent))
				for y in [-.074,.167]:parts.append(F.tube(Vector3(.128,y,-.14),.081,.04,STEEL))
			'blaster':
				parts.append(F.tube(Vector3(0,.227,-.093),.058,.222,STEEL,-1,rot))
				parts.append(F.tube(Vector3(0,.227,-.21),.05,.014,accent,-1,rot,.6))
func offhand():
	if role=='lance':
		parts.append(F.box(Vector3(0,0,-.069),Vector3(.472,.639,.103),DARK))
		for s in [-1,1]:parts.append(F.box(Vector3(.19*s,0,-.128),Vector3(.049,.565,.028),accent))
		parts.append(F.ring(Vector3(0,0,-.128),.101,.142,STEEL,Vector3(PI/2,0,0)))
	elif role=='tools':
		for s in [-1,1]:
			seam(Vector3(s*.054,-.154,0),Vector3(0,.216,0),.03,'#BC4437')
			seam(Vector3(0,.216,0),Vector3(s*.085,.374,0),.036,STEEL)
			seam(Vector3(s*.085,.374,0),Vector3(s*.05,.437,0),.03,STEEL)
	else:gear()

func eyes():
	for s in [-1,1]:
		var x=s*.059
		oval(Vector3(x,-.004,-.129),Vector3(.081,.043,.027),INK)
		oval(Vector3(x,-.007,-.132),Vector3(.073,.035,.026),'#F1E9DD')
		oval(Vector3(x,-.007,-.144),Vector3(.031,.035,.012),'#215059')
		oval(Vector3(x,-.007,-.15),Vector3(.017,.024,.006),INK)
		oval(Vector3(x-.006,.001,-.154),Vector3(.008,.009,.005),'#FFFFFF')
