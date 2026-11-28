import { translations } from './translations.js?v=flush-faceplate';
const requestedLanguage=new URL(location.href).searchParams.get('lang');
const language=Object.hasOwn(translations,requestedLanguage)?requestedLanguage:'en';
const catalog=translations[language]??{};
const t=key=>catalog[key]??key;
document.documentElement.lang=language==='zh'?'zh-Hans':language;
for(const el of document.querySelectorAll('[data-i18n]'))el.textContent=t(el.dataset.i18n);
for(const el of document.querySelectorAll('[data-i18n-label]'))el.setAttribute('aria-label',t(el.dataset.i18nLabel));
const $ = id => document.getElementById(id);
const labels = {tray:'Tray', frame:'Fixed faceplate', keyboard_insert:'Keyboard insert', transport_lid:'Transport lid', port_cover:'Rear-port cover', bezel:'Screen bezel', grille:'Speaker cover', knob:'Knobs',knob_marker:'Marker color'};
const fields = {edge_radius:'Outer edge rounding',wall:'Side-wall thickness',fit:'Body clearance',slide:'Lid and grille clearance',roof:'Lid roof thickness',headroom:'Control clearance',lid_overlap:'Lid overlap',
  knob_wall:'Knob wall thickness',knob_extra:'Thickness above bore',knob_fit:'Knob cap clearance (preview)',
  bezel_corner:'Outer corner radius',bezel_press:'Bezel press-fit clearance',
  grille_pitch:'Hole pitch',grille_opening:'Hole diameter or side'};
const lids = ['keyboard_insert','transport_lid','port_cover'];
const canvas = $('view');
const gl=canvas.getContext('webgl',{alpha:true,antialias:true,premultipliedAlpha:false});
let options, colors, profile, model, sceneMode='play', yaw=.40, pitch=.75, zoom=1;
let version=0, rendered=-1, timer, queued=false, busy=false, exporting=false, raf=0;
let lidImage, lidPreview, lidSelection=0;
const shown=new Set();
const status = message => {
  const text=t(message);
  $('status').textContent=text;
  const line=document.createElement('div');
  line.textContent=`${new Date().toLocaleTimeString(language)} · ${text}`;
  $('log').append(line);
  $('log').scrollTop=$('log').scrollHeight;
};

function addRow(parent, title, control) {
  const row=document.createElement('label');
  row.className='row';control.setAttribute('aria-label',t(title));row.append(t(title),control);$(parent).append(row);
}
const choiceLabels={
  phone_drawer:['Retractable phone drawer',{included:'Side-sliding drawer',rear:'Flat rear-sliding drawer',omitted:'Without drawer'}],
  tilt_feet:['Folding feet',{included:'With feet',print_in_place:'Print-in-place feet',omitted:'Without feet'}],
  keyboard_cover:['Keyboard cover',{included:'Included',omitted:'Omitted'}],
  knob_pattern:['Knob texture',{fluted:'Fluted',diagonal:'Diagonal',knurled:'Knurled',smooth:'Smooth'}],
  knob_shape:['Knob shape',{cylinder:'Cylinder',tapered:'Tapered',mushroom:'Mushroom',pedal:'Pedal style · skirted',pointer:'Pedal style · pointer',metal_cap:'Metal-cap profile',slotted:'Slotted grip',chicken:'Chicken-head pointer',amp_skirt:'Amplifier skirt',knurled_barrel:'Fine-knurled barrel',graduated:'Graduated dial',mw_fine_knurl:'Fine Knurl',mw_hex_nut:'Hex Nut',mw_mini_chicken_head:'Mini Chicken Head',mw_6_flute_synth:'6-Flute Synth',mw_tapered_turret:'Tapered Turret',mw_two_tier_step:'Two-Tier Step',mw_8_point_star:'8-Point Star',mw_12_tooth_cog:'12-Tooth Cog',mw_asymmetric_d_cut:'Asymmetric D-Cut',mw_octa_faceted_crown:'Octa-Faceted Crown'}],
  knob_socket:['Knob socket (preview)',{profile:'Device profile',encoder:'FM-1 encoder',master:'FM-1 master'}],
  knob_mark:['Marker style',{none:'None',side_tab:'Side tab',side_groove:'Side groove with color inlay',side_empty:'Empty side groove',triangle:'Top triangle',dot:'Top dot',top_disc:'Two-tone top disc',radial_line:'Radial indicator line',top_ridge:'Raised top line',top_dots:'Three raised dots'}],
  bezel_shape:['Screen bezel shape',{rounded:'Rounded',cloud:'Cloud',bubble:'Bubble'}],
  bezel_badge:['Logo badge',{none:'None',blank:'Blank badge',engraved:'Engraved label'}],
  grille_style:['Speaker cover',{perforated:'Round perforations',mesh:'Square mesh',closed:'Solid',bezel:'Open bezel',pip:'Print-in-place shutter (test)'}]
};
const inputs = {options:{}, colors:{}};
const angleFields = new Set(['knob_texture_angle','knurl_angle']);
let unit = 'mm';
const inches = 25.4;
const displayLength = mm => unit==='in' ? Number((mm/inches).toFixed(8)) : mm;
const readLength = value => unit==='in' ? Number((value*inches).toFixed(6)) : value;

function formatLength(value, mmDigits, inchDigits) {
  const digits=unit==='in'?inchDigits:mmDigits;
  return displayLength(value).toLocaleString(language,{maximumFractionDigits:digits});
}

function showRelevant(){
  const show=(key,yes,kind='options')=>{const input=inputs[kind][key];if(input)input.closest('.row').hidden=!yes;};
  const keysEnabled=options.keyboard_cover==='included';
  $('show-keyboard_insert').closest('.row').hidden=!keysEnabled;
  document.querySelector('[data-view="keyboard"]').hidden=!keysEnabled;
  show('keyboard_insert',keysEnabled,'colors');
  if(!keysEnabled){
    shown.delete('keyboard_insert');
    if(sceneMode==='keyboard')preset('play');
    else syncView();
  }
  const feetEnabled=options.tilt_feet!=='omitted';
  document.querySelector('[data-view="tilt"]').hidden=!feetEnabled;
  if(!feetEnabled&&sceneMode==='tilt')preset('play');
  const drawerEnabled=feetEnabled&&options.phone_drawer!=='omitted';
  const rearDrawer=options.phone_drawer==='rear';
  show('phone_drawer',feetEnabled);
  document.querySelector('[data-view="drawer"]').hidden=!drawerEnabled;
  $('drawerSocketControl').hidden=rearDrawer;
  $('drawerLockControl').hidden=!rearDrawer;
  if($('drawerTravel').dataset.axis!==(rearDrawer?'rear':'side'))syncDrawerTravel();
  if(!drawerEnabled&&sceneMode==='drawer')preset('play');
  show('bezel_label',options.bezel_badge==='engraved');
  show('knob_texture_angle',options.knob_pattern==='diagonal');
  show('knurl_angle',options.knob_pattern==='knurled');
  show('knob_marker',!['none','side_empty'].includes(options.knob_mark),'colors');
}
function controls(config) {
  $('shutter').onchange=drawSoon;
  $('knobAngle').oninput=()=>{
    $('knobAngleValue').value=$('knobAngle').value+'°';
    drawSoon();
  };
  for(const part of lids){
    const check=document.createElement('input');
    check.type='checkbox';check.id='show-'+part;
    check.onchange=()=>{if(check.checked) shown.add(part); else shown.delete(part); syncView(); drawSoon();};
    addRow('covers',labels[part],check);
  }
  for(const part of ['knob','knob_marker','bezel','keyboard_insert','transport_lid','port_cover','grille','tray','frame']){
    const color=document.createElement('input');
    color.type='color';color.value=colors[part];inputs.colors[part]=color;
    color.oninput=()=>{colors[part]=color.value;drawSoon();};
    addRow('finishes',labels[part],color);
  }
  for(const [key, [label, names]] of Object.entries(choiceLabels)){
    const select=document.createElement('select');
    for(const [value,name] of Object.entries(names))select.add(new Option(t(name),value));
    select.value=options[key];inputs.options[key]=select;
    select.onchange=()=>{
      options[key]=select.value;showRelevant();
      if(key==='phone_drawer'&&sceneMode==='drawer')preset('drawer');
      regenerate();
    };
    addRow('finishes',label,select);
  }
  const badgeLabel=document.createElement('input');
  Object.assign(badgeLabel,{type:'text',maxLength:6,pattern:'[A-Za-z0-9 \\-]*',value:options.bezel_label});
  badgeLabel.placeholder='FM-1';
  badgeLabel.onchange=()=>{
    if(!badgeLabel.reportValidity())return;
    options.bezel_label=badgeLabel.value.toUpperCase();
    badgeLabel.value=options.bezel_label;
    regenerate();
  };
  inputs.options.bezel_label=badgeLabel;
  addRow('finishes','Badge label (up to 6 characters)',badgeLabel);
  for(const [key,[min,max]] of Object.entries(config.limits)){
    const input=document.createElement('input');
    const isAngle=angleFields.has(key);
    Object.assign(input,{type:'number',step:'any',min,max,value:options[key],required:true});
    inputs.options[key]=input;
    input.onchange=()=>{
      if(!input.reportValidity()){
        input.value=isAngle?options[key]:displayLength(options[key]);
        return;
      }
      options[key]=isAngle?input.valueAsNumber:readLength(input.valueAsNumber);
      regenerate();
    };
    addRow(isAngle?'finishes':'parameters',isAngle?t('Texture angle')+' [°]':fields[key],input);
  }
  showRelevant();
}
function syncView(){
  $('drawerControls').hidden=sceneMode!=='drawer';
  for(const p of lids)$('show-'+p).checked=shown.has(p);
  for(const b of document.querySelectorAll('[data-view]')){
    const matches=sceneMode===b.dataset.view &&
      (sceneMode==='exploded'||sceneMode==='bottom'||sceneMode==='tilt'||sceneMode==='drawer'||(sceneMode==='play'?shown.size===0:sceneMode==='keyboard'?shown.size===1&&shown.has('keyboard_insert'):shown.has('transport_lid')));
    b.setAttribute('aria-pressed',String(matches));
  }
}
function preset(mode){
  sceneMode=mode;shown.clear();zoom=mode==='bottom'?.85:1;
  if(mode==='closed'||mode==='rear'||mode==='exploded')
    lids.filter(p=>p!=='keyboard_insert'||options.keyboard_cover==='included').forEach(p=>shown.add(p));
  if(mode==='rear')shown.delete('port_cover');
  if(mode==='keyboard')shown.add('keyboard_insert');
  const tiltYaw = options.phone_drawer!=='omitted' ? .32 : 1.25;
  yaw=mode==='drawer'?(options.phone_drawer==='rear'?2.55:.18):mode==='tilt'?tiltYaw:mode==='rear'?3.05:.4;
  pitch=mode==='drawer'?.55:mode==='tilt'?.22:mode==='bottom'?-1.22:mode==='rear'?.25:mode==='exploded'?.48:.75;
  syncView();draw();
}
function drawSoon(){if(!raf)raf=requestAnimationFrame(()=>{raf=0;draw();});}
function renderer(){
  if(!gl)throw new Error('Enable WebGL to view the case.');
  const program=gl.createProgram();
  const shaders=[
    [gl.VERTEX_SHADER,`
      attribute vec4 point;
      uniform vec3 offset;
      uniform vec4 view;
      uniform vec2 scale;
      uniform vec2 mirror;
      uniform float turn;
      uniform vec2 spin;
      uniform vec2 hinge;
      uniform vec2 tilt;
      uniform vec4 lidBounds;
      varying float light;
      varying mediump vec3 artworkPoint;
      void main(){
        vec2 xy=mix(point.xy,2.0 * mirror-point.xy,turn);
        xy=vec2(xy.x*spin.x-xy.y*spin.y,xy.x*spin.y+xy.y*spin.x);
        vec2 yz=vec2(xy.y*hinge.x-point.z*hinge.y,xy.y*hinge.y+point.z*hinge.x);
        vec3 p=vec3(xy.x,yz)+offset;
        p.yz=vec2(p.y*tilt.x-p.z*tilt.y,p.y*tilt.y+p.z*tilt.x);
        float across=-p.x*view.y+p.y*view.x;
        gl_Position=vec4((p.x*view.x+p.y*view.y)*scale.x,
          (across*view.w+p.z*view.z)*scale.y-0.04,
          (across*view.z-p.z*view.w)/240.0,1.0);
        light=abs(point.w);
        artworkPoint=vec3(vec2(0.05)+0.90*(point.xy-lidBounds.xy)*lidBounds.zw,float(point.w<0.0));
      }
    `],
    [gl.FRAGMENT_SHADER,`
      precision mediump float;
      uniform vec3 color;
      uniform bool showArtwork;
      uniform sampler2D artwork;
      varying float light;
      varying mediump vec3 artworkPoint;
      void main(){
        vec3 surface=color;
        if(showArtwork && artworkPoint.z>0.5)
          surface=texture2D(artwork,vec2(artworkPoint.x,1.0-artworkPoint.y)).rgb;
        gl_FragColor=vec4(surface*light,1.0);
      }
    `]
  ];
  for(const [type,source] of shaders){
    const shader=gl.createShader(type);
    gl.shaderSource(shader,source);gl.compileShader(shader);
    if(!gl.getShaderParameter(shader,gl.COMPILE_STATUS))throw new Error(gl.getShaderInfoLog(shader));
    gl.attachShader(program,shader);
  }
  gl.linkProgram(program);
  if(!gl.getProgramParameter(program,gl.LINK_STATUS))throw new Error(gl.getProgramInfoLog(program));
  gl.useProgram(program);
  gl.enable(gl.DEPTH_TEST);gl.enable(gl.CULL_FACE);
  const point=gl.getAttribLocation(program,'point');
  gl.enableVertexAttribArray(point);
  return {point,...Object.fromEntries(['offset','view','scale','mirror','turn','spin','hinge','tilt','color','lidBounds','showArtwork']
    .map(name=>[name,gl.getUniformLocation(program,name)]))};
}

let program;
function draw(){
  const w=canvas.clientWidth,h=canvas.clientHeight,dpr=Math.min(devicePixelRatio,2);
  if(!model||!w||!h)return;
  if(canvas.width!==Math.round(w*dpr)||canvas.height!==Math.round(h*dpr)){
    canvas.width=Math.round(w*dpr);canvas.height=Math.round(h*dpr);
  }
  program||=renderer();
  gl.viewport(0,0,canvas.width,canvas.height);
  gl.clear(gl.COLOR_BUFFER_BIT|gl.DEPTH_BUFFER_BIT);
  gl.uniform4f(program.view,Math.cos(yaw),Math.sin(yaw),Math.cos(pitch),Math.sin(pitch));
  const exploded=sceneMode==='exploded';
  const tilted=sceneMode==='tilt'&&model.tilt_foot;
  const tilt=tilted?model.tilt_foot.tilt*Math.PI/180:0;
  const socketOffset=model.phone_drawer?.socketOffset??0;
  const rearTravel=model.phone_drawer?.rearTravel??0;
  const drawerLocked=sceneMode==='drawer'&&rearTravel>0&&$('drawerLock').checked;
  const socket=Number($('drawerSocket').value);
  const travelFactor=sceneMode==='drawer'?Number($('drawerTravel').value)/100:exploded?1:0;
  const travel=socketOffset*travelFactor;
  const travelY=rearTravel*travelFactor;
  if(sceneMode==='drawer')$('drawerTravelValue').value=formatLength(travelY||travel,1,2)+' '+unit;
  gl.uniform2f(program.tilt,Math.cos(tilt),Math.sin(tilt));
  const spread={phone_drawer:-79,drawer_stop:-97,tilt_foot:options.tilt_feet==='print_in_place'?-44:-60,tilt_stand:-44,tray:-18,grille:-27,grille_rotor:-27,frame:20,knob:31,knob_marker:31,bezel:36,transport_lid:72,keyboard_insert:42,port_cover:20};
  const center=(model.tray.bounds[1][1]+model.tray.bounds[0][1])/2;
  const scale=Math.min(w/((exploded?245:205)+Math.abs(travel)+Math.abs(travelY)),h/((exploded?235:164)+Math.abs(travelY)))*zoom;
  gl.uniform2f(program.scale,2*scale/w,2*scale/h);
  const knobAngle=Number($('knobAngle').value)*Math.PI/180;
  for(const [name,m] of Object.entries(model)){
    if(!$('showDevice').checked&&['device','screen_glass','port_visual'].includes(name))continue;
    if(lids.includes(name)&&!shown.has(name))continue;
    const preview=name==='transport_lid'&&lidImage&&$('exportPrinter').value==='U1'&&updateLidPreview(m);
    gl.uniform1i(program.showArtwork,Boolean(preview));
    if(preview){
      const {bounds}=preview;
      gl.uniform4f(program.lidBounds,bounds.x,bounds.y,1/bounds.width,1/bounds.height);
    }
    gl.uniform2f(program.hinge,...(tilted&&name==='tilt_foot'?[0,1]:[1,0]));
    const flip=name==='grille_rotor'&&$('shutter').checked;
    const rgb=parseInt((colors[name==='grille_rotor'?'grille':name]??(name==='device'?'#988d78':name==='port_visual'?'#201f1a':'#25585c')).slice(1),16);
    gl.uniform3fv(program.color,[16,8,0].map(bits=>((rgb>>bits)&255)/255));
    gl.uniform1f(program.turn,Number(flip));
    const angle=name==='knob'||name==='knob_marker'?knobAngle:0;
    gl.uniform2f(program.spin,Math.cos(angle),Math.sin(angle));
    gl.uniform2fv(program.mirror,m.pivot??[0,0]);
    if(!m.buffer){
      const light=lighting(m);
      const vertices=new Float32Array(m.faces.flatMap((face,i)=>{
        // A negative light value marks a triangle on the lid's flat outer face.
        const outer=name==='transport_lid'&&face.every(j=>m.vertices[j][2]===m.bounds[1][2]);
        return face.flatMap(j=>[...m.vertices[j],outer?-light[i]:light[i]]);
      }));
      m.buffer=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,m.buffer);
      gl.bufferData(gl.ARRAY_BUFFER,vertices,gl.STATIC_DRAW);
    }
    gl.bindBuffer(gl.ARRAY_BUFFER,m.buffer);
    gl.vertexAttribPointer(program.point,4,gl.FLOAT,false,0,0);
    const offsets=name==='drawer_stop'&&drawerLocked?[...m.offsets,m.lockOffset]:m.offsets;
    for(const shift of offsets){
      const fan=exploded?(name==='keyboard_insert'?-34:name==='transport_lid'?22:name==='port_cover'?34:0):0;
      const drawerShift=name==='phone_drawer'?travel:name==='drawer_stop'?travel+socket*socketOffset:0;
      const drawerShiftY=name==='phone_drawer'||name==='drawer_stop'?travelY:0;
      gl.uniform3f(program.offset,shift[0]+drawerShift-travel/2,shift[1]+drawerShiftY-travelY/2-center+fan,shift[2]-15+(exploded?(spread[name]??0)-13:0));
      gl.drawArrays(gl.TRIANGLES,0,m.faces.length*3);
    }
  }
}
function lighting(m){
  return m.faces.map(([i,j,k])=>{
    const a=m.vertices[i],b=m.vertices[j],c=m.vertices[k];
    const u=b.map((v,q)=>v-a[q]),v=c.map((n,q)=>n-a[q]);
    const x=u[1]*v[2]-u[2]*v[1],y=u[2]*v[0]-u[0]*v[2],z=u[0]*v[1]-u[1]*v[0];
    return .78+.31*(-.35*x-.4*y+.82*z)/(Math.hypot(x,y,z)||1);
  });
}
function dimensions(names){
  const lo=[Infinity,Infinity,Infinity],hi=lo.map(()=>-Infinity);
  for(const name of names)for(const t of model[name].offsets)for(let i=0;i<3;i++){
    lo[i]=Math.min(lo[i],model[name].bounds[0][i]+t[i]);
    hi[i]=Math.max(hi[i],model[name].bounds[1][i]+t[i]);
  }
  return hi.map((v,i)=>v-lo[i]);
}
function measure(){
  const open=dimensions(Object.keys(model).filter(n=>!lids.includes(n)));
  const closed=dimensions(Object.keys(model));
  const format=dims=>dims.map(v=>formatLength(v,1,3)).join(' × ')+' '+unit;
  $('openDim').textContent=format(open);$('closedDim').textContent=format(closed);
  $('warnings').textContent=t(options.grille_style==='closed'
    ?'The solid insert covers the speaker outlet.'
    :'Leave clearance beneath the case for sound.');
}
async function api(url,extra={}){
  const res=await fetch(url,{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({options,colors,profile,...extra})});
  if(!res.ok)throw new Error(t(await res.text()));return res;
}
function buttons(enabled){
  $('download').disabled=!enabled||exporting||($('exportBundle').value==='FullSpectrum'&&!lidImage);
  for(const id of ['exportPrinter','exportMaterial','exportBundle','lidArtwork'])$(id).disabled=exporting;
}
function exportOptions(){
  return {printer:$('exportPrinter').value,material:$('exportMaterial').value,bundle:$('exportBundle').value};
}
function syncExport(){
  const {printer}=exportOptions();
  const universal=printer==='universal';
  const supported=printer==='U1';
  const artworkOption=$('exportBundle').querySelector('[value="FullSpectrum"]');
  artworkOption.hidden=artworkOption.disabled=!supported;
  if(!supported&&$('exportBundle').value==='FullSpectrum')$('exportBundle').value='Komplet';
  const artwork=$('exportBundle').value==='FullSpectrum';
  $('lidArtworkRow').hidden=!supported;
  $('exportMaterialRow').hidden=universal||artwork;
  $('exportHint').textContent=artwork?t('Unzip and open the textured OBJ in FullSpectrum.'):
    t(universal?'3MF, STL, palette and settings':'Single-filament 3MF project · ready to slice')+' · '+formatLength(profile.master_bore_d,3,4)+' / '+formatLength(profile.encoder_bore_d,3,4)+' '+unit;
  buttons(rendered===version&&!busy&&!queued);
  drawSoon();
}

function lidArtworkBounds(lid){
  const top=lid.bounds[1][2];
  const flat=lid.vertices.filter(v=>v[2]===top);
  const x=Math.min(...flat.map(v=>v[0])),y=Math.min(...flat.map(v=>v[1]));
  return {x,y,width:Math.max(...flat.map(v=>v[0]))-x,height:Math.max(...flat.map(v=>v[1]))-y};
}

function makeLidTexture(image,{width,height}){
  const margin=Math.max(5,.3*(profile.corner+options.wall+options.fit+options.slide+1.55));
  if(Math.min(width,height)<=2*margin)throw new Error(t('The flat area of the lid is too small.'));
  const texture=document.createElement('canvas');
  texture.width=texture.height=1024;
  const ctx=texture.getContext('2d');
  ctx.fillStyle=colors.transport_lid;
  ctx.fillRect(0,0,1024,1024);
  const scale=Math.min((width-2*margin)/image.naturalWidth,(height-2*margin)/image.naturalHeight);
  const w=921.6*scale*image.naturalWidth/width;
  const h=921.6*scale*image.naturalHeight/height;
  ctx.drawImage(image,(1024-w)/2,(1024-h)/2,w,h);
  return texture;
}

function updateLidPreview(lid){
  const color=colors.transport_lid;
  if(lidPreview?.lid!==lid||lidPreview.color!==color){
    const bounds=lidArtworkBounds(lid);
    const texture=lidPreview?.texture??gl.createTexture();
    let source;
    try{source=makeLidTexture(lidImage,bounds);}
    catch(e){status(e.message);}
    if(source){
      gl.bindTexture(gl.TEXTURE_2D,texture);
      gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA,gl.RGBA,gl.UNSIGNED_BYTE,source);
      gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,gl.LINEAR_MIPMAP_LINEAR);
      gl.generateMipmap(gl.TEXTURE_2D);
    }
    lidPreview={lid,color,bounds,texture,source};
  }
  return lidPreview.source&&lidPreview;
}

async function readLidImage(file){
  if(file.size>20*1024*1024)throw new Error(t('Choose an image up to 20 MB.'));
  const url=URL.createObjectURL(file);
  try{
    const image=new Image();
    image.src=url;
    await image.decode();
    return image;
  }finally{URL.revokeObjectURL(url);}
}
function regenerate(){
  version++;queued=true;buttons(false);status('Rebuilding geometry…');
  clearTimeout(timer);timer=setTimeout(refresh,250);
}
async function refresh(){
  if(busy||!queued)return;
  const token=version;queued=false;busy=true;
  try{
    const next=await (await api('/scene')).json();
    if(token!==version)return;
    program||=renderer();
    for(const m of Object.values(model??{}))if(m.buffer)gl.deleteBuffer(m.buffer);
    model=next;$('shutterControl').hidden=!model.grille_rotor;rendered=token;measure();draw();buttons(true);
    status('Prototype profile · check the fit on your unit.');
  }catch(e){if(token===version){status(t('Model error')+': '+e.message);buttons(false);}}
  finally{busy=false;if(queued)refresh();}
}
async function download(){
  exporting=true;buttons(false);status('Preparing print files…');
  try{
    const request=exportOptions();
    const universal=request.printer==='universal';
    const sample=request.bundle==='Przymiarki';
    const artwork=request.bundle==='FullSpectrum';
    const route=artwork?'/fullspectrum-lid?printer=U1':
      universal?(sample?'/samples':'/export'):'/project?'+new URLSearchParams(request);
    const texture=artwork?{texture:makeLidTexture(lidImage,lidArtworkBounds(model.transport_lid)).toDataURL('image/png').split(',')[1]}:{};
    const response=await api(route,texture);
    const url=URL.createObjectURL(await response.blob()),a=document.createElement('a');
    a.href=url;
    a.download=universal?(sample?'FM1-przymiarki.zip':'FM1-case360.zip'):
      response.headers.get('Content-Disposition').split('"')[1];
    a.click();
    setTimeout(()=>URL.revokeObjectURL(url),30000);status(universal||artwork?'ZIP archive ready.':'3MF project ready.');
  }catch(e){status(t('Export error')+': '+e.message);}
  finally{exporting=false;buttons(rendered===version&&!busy&&!queued);}
}
let drag;
canvas.onpointerdown=e=>{drag=[e.clientX,e.clientY];canvas.setPointerCapture(e.pointerId);};
canvas.onpointermove=e=>{if(!drag)return;yaw+=(e.clientX-drag[0])*.01;
  pitch=Math.max(-1.5,Math.min(1.5,pitch+(e.clientY-drag[1])*.01));drag=[e.clientX,e.clientY];drawSoon();};
canvas.onlostpointercapture=()=>drag=null;
canvas.onkeydown=e=>{const keys={ArrowLeft:[-.12,0],ArrowRight:[.12,0],ArrowUp:[0,.12],ArrowDown:[0,-.12]};
  if(keys[e.key]){e.preventDefault();yaw+=keys[e.key][0];pitch=Math.max(-1.5,Math.min(1.5,pitch+keys[e.key][1]));drawSoon();}};
$('zoomOut').onclick=()=>{zoom=Math.max(.45,zoom/1.15);drawSoon();};
$('zoomIn').onclick=()=>{zoom=Math.min(2.3,zoom*1.15);drawSoon();};
new ResizeObserver(drawSoon).observe(canvas);
$('download').onclick=download;
$('drawerTravel').oninput=drawSoon;
$('showDevice').onchange=drawSoon;
function syncDrawerTravel(){
  const socket=Number($('drawerSocket').value);
  const slider=$('drawerTravel');
  const rear=options.phone_drawer==='rear';
  $('drawerLock').checked=false;
  slider.disabled=false;
  slider.dataset.axis=rear?'rear':'side';
  slider.min=rear?0:-100*(1+socket);
  slider.max=rear?100:100*(1-socket);
  slider.value=rear||socket===0?100:-200*socket;
  drawSoon();
}
$('drawerSocket').onchange=syncDrawerTravel;
$('drawerLock').onchange=()=>{
  const slider=$('drawerTravel');
  slider.disabled=$('drawerLock').checked;
  if(slider.disabled)slider.value=Number(slider.value)<50?slider.min:slider.max;
  drawSoon();
};
$('exportPrinter').onchange=syncExport;
$('exportBundle').onchange=syncExport;
$('lidArtwork').onchange=async e=>{
  const file=e.target.files[0];
  const selection=++lidSelection;
  lidImage=null;
  if(lidPreview)gl.deleteTexture(lidPreview.texture);
  lidPreview=null;
  syncExport();
  if(!file)return;
  try{
    const image=await readLidImage(file);
    if(lidSelection!==selection)return;
    lidImage=image;
    if(exportOptions().printer==='U1'){
      $('exportBundle').value='FullSpectrum';
      preset('closed');
    }
  }catch(error){
    if(lidSelection===selection)status(t('Image error')+': '+error.message);
  }finally{syncExport();}
};
try{
  const cfg=await (await fetch('/defaults')).json();
  let previous={};
  try{previous=JSON.parse(sessionStorage.getItem('fm1-language-state')??'{}');}catch{}
  sessionStorage.removeItem('fm1-language-state');
  options={...cfg.options,...previous.options};colors={...cfg.colors,...previous.colors};
  profile={...cfg.profile,...previous.profile};
  for(const [key,id] of Object.entries({printer:'exportPrinter',material:'exportMaterial',bundle:'exportBundle'})){
    if(previous.export?.[key])$(id).value=previous.export[key];
  }
  unit=sessionStorage.getItem('fm1-length-unit')==='in'?'in':'mm';
  $('unit').value=unit;
  syncExport();
  $('language').value=language;
  $('language').onchange=e=>{
    sessionStorage.setItem('fm1-language-state',JSON.stringify({options,colors,profile,export:exportOptions()}));
    const url=new URL(location.href);url.searchParams.set('lang',e.target.value);location.href=url.href;
  };
  const boreKeys=['master_bore_d','encoder_bore_d'];
  function showMeasurements(values){
    for(const key of boreKeys){
      const input=$(key);
      input.value=displayLength(values[key]??cfg.profile[key]);
      input.min=displayLength(.01);
      const label=input.labels[0].firstElementChild;
      label.textContent=t(label.dataset.i18n).replace('[mm]',`[${unit}]`);
    }
  }
  function syncLengthFields(){
    for(const [key,[min,max]] of Object.entries(cfg.limits)){
      if(angleFields.has(key))continue;
      const input=inputs.options[key];
      Object.assign(input,{min:displayLength(min),max:displayLength(max),value:displayLength(options[key])});
      const label=`${t(fields[key])} [${unit}]`;
      input.labels[0].firstChild.textContent=label;
      input.setAttribute('aria-label',label);
    }
    let draft=profile;
    try{draft=JSON.parse($('profile').value)??profile;}catch{}
    showMeasurements(draft);
    syncExport();
    if(model)measure();
  }
  $('unit').onchange=()=>{
    unit=$('unit').value;
    sessionStorage.setItem('fm1-length-unit',unit);
    syncLengthFields();
  };
  for(const key of boreKeys)$(key).oninput=()=>{
    if(!$(key).validity.valid)return;
    try{
      const draft=JSON.parse($('profile').value);
      draft[key]=readLength($(key).valueAsNumber);
      $('profile').value=JSON.stringify(draft,null,2);
    }catch{status('Check the syntax of the FM-1 profile JSON.');}
  };
  $('profile').oninput=()=>{
    try{showMeasurements(JSON.parse($('profile').value));}catch{}
  };
  $('profile').value=JSON.stringify(profile,null,2);
  showMeasurements(profile);
  $('applyProfile').onclick=()=>{
    if(!boreKeys.every(key=>$(key).reportValidity()))return;
    try{profile={...cfg.profile,...JSON.parse($('profile').value)};syncExport();regenerate();}
    catch {status('Check the syntax of the FM-1 profile JSON.');}
  };
  $('loadVariant').onchange=async e=>{
    try{
      const config=JSON.parse(await e.target.files[0].text());
      options={...cfg.options,...config.options};
      if(['square','octagonal','soft','custom'].includes(options.bezel_shape)){
        if(options.bezel_shape==='soft')options.bezel_corner=7.5;
        if(options.bezel_shape==='custom')options.bezel_corner=Math.max(4,options.bezel_corner);
        options.bezel_shape='rounded';
      }
      const savedColors={...config.colors};
      if(savedColors.keys_lid) savedColors.keyboard_insert??=savedColors.keys_lid;
      if(savedColors.panel_lid) savedColors.transport_lid??=savedColors.panel_lid;
      delete savedColors.keys_lid;
      delete savedColors.panel_lid;
      colors={...cfg.colors,...savedColors};
      profile={...cfg.profile,...config.profile};
      for(const kind of ['options','colors']){
        const values=kind==='options'?options:colors;
        for(const [key,input] of Object.entries(inputs[kind]))input.value=values[key];
      }
      $('profile').value=JSON.stringify(profile,null,2);
      syncLengthFields();showRelevant();regenerate();
    }catch{status('Choose a valid wariant.json file.');}
    finally{e.target.value='';}
  };
  controls(cfg);syncLengthFields();document.querySelectorAll('[data-view]').forEach(b=>b.onclick=()=>preset(b.dataset.view));
  const drawerView=new URL(location.href).searchParams.get('view')==='drawer'
    && !document.querySelector('[data-view="drawer"]').hidden;
  preset(drawerView?'drawer':'play');regenerate();
}catch(e){status(t('Start the generator with ./start.')+' '+e.message);}
