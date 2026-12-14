extends RefCounted

const SHADER_SOURCE := """
shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;
uniform vec4 base_color : source_color;
uniform int kind = 0;
uniform sampler2D material_atlas : source_color, filter_nearest, repeat_enable;
uniform bool has_atlas = false;
uniform sampler2D micro_texture : source_color, filter_nearest, repeat_enable;
uniform bool has_micro = false;
uniform float micro_mean = 0.5;
uniform float micro_strength = 0.4;
uniform int atlas_cell = 0;
uniform bool soften_edge = false;
uniform bool cliff_strata = false;
uniform float wind_time = 0.0;
uniform float wind_x = 0.0;
uniform bool wind_reduced = false;
varying vec3 at;
varying vec3 normal_world;
float hash(vec3 p) { return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453); }
void vertex() {
	if((kind == 12 || kind == 13) && !wind_reduced) {
		vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
		float tick=floor(wind_time*10.0)/10.0;
		float gust=pow(max(0.0,sin(tick*.68-world.x/185.0-world.y/420.0)),4.0);
		float wave=sin(tick*3.1-world.x/70.0-world.y/190.0);
		float strength=clamp(abs(wind_x)/22.0,0.0,1.25);
		float drift=round((1.1+wave*.65)*gust*strength)*sign(wind_x);
		VERTEX.x+=drift*COLOR.r;
	}
	at=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	normal_world=normalize((MODEL_MATRIX*vec4(NORMAL,0.0)).xyz);
}
void fragment() {
	if(abs(normal_world.z)>.85) NORMAL=normalize((VIEW_MATRIX*vec4(0.0,0.0,1.0,0.0)).xyz);
	vec2 planar=abs(normal_world.z)>.6 ? at.xy : abs(normal_world.y)>.6 ? at.xz : at.yz;
	vec2 pixel=floor(planar/6.0);
	if(soften_edge && COLOR.a < hash(vec3(pixel,17.0))) discard;
	float fine=floor(hash(vec3(pixel,0.0))*5.0)/4.0;
	vec2 broad_at=planar/160.0;
	vec2 blend=smoothstep(vec2(0.0),vec2(1.0),fract(broad_at));
	vec2 cell=floor(broad_at);
	float patch=mix(mix(hash(vec3(cell,0.0)),hash(vec3(cell+vec2(1,0),0.0)),blend.x),mix(hash(vec3(cell+vec2(0,1),0.0)),hash(vec3(cell+vec2(1,1),0.0)),blend.x),blend.y);
	vec3 color=base_color.rgb*(.985+fine*.012+(patch-.5)*.055);
	if(has_micro) {
		vec3 texel=texture(micro_texture,fract(planar/128.0)).rgb;
		float luma=dot(texel,vec3(.299,.587,.114));
		float detail=clamp((luma-micro_mean)*micro_strength,-.16,.16);
		color*=1.0+floor(detail*24.0+0.5)/24.0;
	}
	if(has_atlas) {
		vec2 tile=fract(planar/150.0);
		vec2 origin=vec2(float(atlas_cell%3)/3.0,float(atlas_cell/3)/2.0);
		vec3 texel=texture(material_atlas,origin+tile*vec2(1.0/3.0,.5)).rgb;
		color*=.94+texel*.12;
	}
	if(kind==1 && abs(normal_world.z)>.85) {
		vec2 clump_cell=floor(planar/54.0);
		float clump_seed=hash(vec3(clump_cell,37.0));
		vec2 clump_at=mod(planar,54.0)-vec2(15.0+clump_seed*25.0,14.0+fract(clump_seed*7.17)*25.0);
		vec2 block=floor(clump_at/6.0);
		float blade=(1.0-step(.5,abs(block.x)))*(1.0-step(.5,abs(block.y)));
		blade+=((1.0-step(.5,abs(block.x-1.0)))+(1.0-step(.5,abs(block.x+1.0))))*(1.0-step(.5,abs(block.y-1.0)));
		float tufts=step(.73,clump_seed)*min(1.0,blade);
		color=mix(color,color*vec3(.70,.82,.68),tufts*.58);
	}
	if(kind==16 && abs(normal_world.z)>.85) {
		// Packed earth has broad compressed patches and warm sunlit mineral flecks.
		vec2 grit=floor(planar/12.0);
		color*=mix(vec3(.86,.93,.95),vec3(1.09,1.02,.91),patch);
		float pebble=step(.92,hash(vec3(grit,8.0)));
		float speck=step(.87,hash(vec3(grit*2.0,13.0)));
		float warm_stone=step(.95,hash(vec3(grit,29.0)));
		color=mix(color,vec3(.48,.47,.38),pebble*.13);
		color=mix(color,vec3(.83,.74,.58),warm_stone*.14);
		color*=1.0-speck*.030;
		if(soften_edge) color*=mix(.92,1.02,smoothstep(.15,.85,COLOR.a));
	}
	if(kind==3) {
		// A sparse, stepped mineral grain follows the face instead of the mesh triangles.
		vec2 mineral=floor(planar/13.0);
		float grain=hash(vec3(mineral,3.0));
		float vein=hash(vec3(floor((mineral+vec2(floor(mineral.y/7.0)*3.0,0.0))/7.0),21.0));
		float chip=step(.93,grain)*step(.46,vein);
		float pale=step(.88,grain)*step(.62,vein);
		color*=1.0-chip*.13+pale*.045;
		if(cliff_strata && abs(normal_world.z)<.8) {
			float shelf=at.z+mod(floor(planar.x/38.0)*7.0,11.0)-5.0;
			float bed=floor(shelf/27.0);
			float seam=(1.0-step(3.5,mod(shelf,27.0)))*step(.20,vein);
			float tone=mod(bed,3.0)*.5;
			color*=mix(vec3(.87,.94,.94),vec3(1.05,1.03,.99),tone);
			color*=1.0-seam*.22;
		}
	}
	if(kind==4 || kind==6) {
		float seam=step(21.0,mod(planar.x,23.0));
		float fiber=step(.80,hash(vec3(floor(planar.x/2.5),floor(planar.y/14.0),4.0)));
		color*=1.0-seam*.22-fiber*.025;
	}
	if(kind==11) {
		vec2 pixel=floor(planar/4.0)*4.0;
		float board=floor(pixel.x/23.0);
		float cross=mod(pixel.x,23.0);
		float board_offset=mod(board,3.0)*52.0;
		float along=mod(pixel.y+board_offset,156.0);
		float segment=floor((pixel.y+board_offset)/156.0);
		color*=mix(.94,1.06,hash(vec3(board,0.0,11.0)));
		float seam=step(20.0,cross);
		float bright_edge=1.0-step(3.0,cross);
		color*=1.0-seam*.23+bright_edge*.055;
		float end_seam=1.0-step(4.0,along);
		float end_highlight=step(4.0,along)*(1.0-step(8.0,along));
		color*=1.0-end_seam*.09+end_highlight*.025;
		float fiber=step(.82,hash(vec3(floor(pixel.x/8.0),floor(pixel.y/18.0),board+11.0)));
		color*=1.0-fiber*.09;
		vec2 knot_center=vec2(6.0+hash(vec3(board,segment,12.0))*10.0,23.0+hash(vec3(board,segment,17.0))*36.0);
		float ring=length((vec2(cross,along)-knot_center)*vec2(.28,.14));
		float knot=(1.0-smoothstep(.45,.75,ring))*.16;
		knot+=(smoothstep(.8,1.0,ring)-smoothstep(1.2,1.4,ring))*.09;
		color*=1.0-knot*step(.48,hash(vec3(board,segment,29.0)));
		float nail=(1.0-step(2.2,abs(cross-6.0)))*(1.0-step(2.2,abs(along-8.0)));
		color=mix(color,vec3(.30,.24,.18),nail*.72);
	}
	if(kind==5) {
		float course=step(25.0,mod(planar.y,28.0));
		float fiber=step(2.5,mod(planar.x+floor(planar.y/28.0)*7.0,4.0));
		color*=1.0-course*.18-fiber*.03;
	}
	if(kind==15) {
		float row=floor(planar.y/19.0);
		float span=mod(planar.y,19.0);
		float end=step(18.0,mod(planar.x+mod(row,2.0)*10.0,20.0));
		float straw=step(.76,hash(vec3(floor(planar.x/9.0),row,15.0)));
		color*=1.04-step(15.0,span)*.16-end*.045+straw*.07;
	}
	if(kind==9) {
		float fiber=hash(vec3(floor(planar.x/9.0),floor(planar.y/2.7),9.0));
		color*=.96+fiber*.045;
	}
	if(kind==10) {
		vec2 thread=floor(planar/3.0);
		float weave=mod(thread.x+thread.y,2.0);
		float band=step(18.0,mod(planar.x,24.0));
		color*=.90+weave*.12+band*.10;
	}
	if(kind==8) color*=.92+step(13.0,mod(planar.x,18.0))*.12;
	float side=1.0-smoothstep(.28,.82,abs(normal_world.z));
	if(kind==1) color*=mix(vec3(1.0),vec3(.91,.95,.96),side);
	if(kind==3) {
		float ledge=clamp((normal_world.z+.15)*1.4,0.0,1.0);
		color*=mix(vec3(.70,.79,.82),vec3(1.03,1.04,1.00),ledge);
	}
	if(kind==4 || kind==5 || kind==6 || kind==11 || kind==15) color*=mix(vec3(1.0),vec3(.94,.91,.96),side);
	ALBEDO=color;
	ROUGHNESS=.96;
	SPECULAR=.08;
}
"""
var _shader: Shader
var _cache: Dictionary = {}
var _atlas: Texture2D

func _init() -> void:
	_shader=Shader.new()
	_shader.code=SHADER_SOURCE
	for path in ["res://resources/art/land-materials-v1.png","res://resources/art/land-material-atlas.png","res://resources/art/land-materials-atlas.png"]:
		if ResourceLoader.exists(path):
			_atlas=load(path)
			break

func get_material(id: String) -> ShaderMaterial:
	var key: String={"bridge":"wood","cliff":"stone"}.get(id,id)
	if _cache.has(key): return _cache[key]
	var types: Dictionary={"dirt":[16,"a78a69",0],"grass":[1,"709665",-1],"sand":[2,"e0c58c",-1],"stone":[3,"7a8e88",1],"wood":[4,"a57b50",2],"dock":[11,"95714e",2],"thatch":[15,"b99258",4],"bamboo":[6,"c9b17d",3],"leaves":[7,"657361",5],"wind_leaves":[12,"657361",5],"metal":[8,"344a4b",-1],"bridge_board":[9,"a18760",-1],"bridge_board_light":[9,"ad926a",-1],"bridge_board_dark":[9,"947853",-1],"terracotta":[0,"bb7e58",-1],"cloth_cream":[0,"e2cfa1",-1],"office_shell":[8,"c6c5b4",-1],"office_glass":[8,"425e65",-1],"corporate_copper":[8,"a76045",-1],"roof_tiles":[5,"b87854",-1],"woven_teal":[10,"568779",-1],"paper":[0,"d5c092",-1]}
	types["wind_flower"]=[13,"bc9c7e",-1]
	var data: Array=types.get(key,types.stone)
	var material:=ShaderMaterial.new()
	material.shader=_shader
	material.set_shader_parameter("kind",int(data[0]))
	material.set_shader_parameter("base_color",Color(str(data[1])))
	var tile: String={"dirt":"dirt","grass":"grass","sand":"sand","stone":"limestone"}.get(key,"")
	var tile_path:="res://resources/art/library/crawl/"+tile+".png"
	var has_micro:=tile!="" and ResourceLoader.exists(tile_path)
	material.set_shader_parameter("has_micro",has_micro)
	if has_micro: material.set_shader_parameter("micro_texture",load(tile_path))
	var micro_tuning: Dictionary={"grass":[.192,.90],"dirt":[.334,.50],"sand":[.469,.45],"stone":[.513,.40]}
	if micro_tuning.has(key):
		material.set_shader_parameter("micro_mean",float(micro_tuning[key][0]))
		material.set_shader_parameter("micro_strength",float(micro_tuning[key][1]))
	material.set_shader_parameter("has_atlas",not has_micro and _atlas!=null and int(data[2])>=0)
	if _atlas: material.set_shader_parameter("material_atlas",_atlas)
	material.set_shader_parameter("atlas_cell",maxi(0,int(data[2])))
	_cache[key]=material
	return material

func get_edge_material(id: String) -> ShaderMaterial:
	var key:="edge_"+id
	if not _cache.has(key):
		var material:=get_material(id).duplicate() as ShaderMaterial
		material.set_shader_parameter("soften_edge",true)
		_cache[key]=material
	return _cache[key]
