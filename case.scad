// FM-1 Case 360. Millimetres. X centred, Y from keyboard to ports, Z from table.
// Default hardware dimensions for direct Customizer use; generator loads profile.json.
part="assembly"; // [assembly,tray,frame,keyboard_insert,transport_lid,port_cover,bezel,grille,knob,knob_marker,device]
body_w=161.5;
body_d=96.5;
body_h=18.7;
corner=9.0;
foot_h=2.9;
foot_d=13.6;
feet=[[-67.8, 14.1], [67.8, 14.1], [-67.8, 82.6], [67.8, 82.6]];
knobs=[[-67.3, 81.3], [-50.1, 81.3], [-67.3, 64.3], [-50.1, 64.3], [10.3, 81.3], [28.5, 81.3], [46.8, 81.3], [65.0, 81.3]];
knob_d=8.1;
knob_h=7;
screen=[-19.9, 70.1];
glass=[38.4, 38.5];
display=[28.1, 28.1];
keyboard=[0.1, 23.6, 149.8, 35.6];
buttons=[[-58.9, 50.9, 25.1, 8.0, 1.6], [37.8, 58.5, 64.8, 22.8, 2.8]];
speaker=[-57.9, 34.0, 27.5];
port_x=-25.5;
port_w=72;
port_bottom=0.5;
split_y=43.7;
key_h=1.4;
button_h=1.4;
port_plugs=[[-5.5, 9.4, 14, 13], [-18.2, 9.4, 12, 11], [-31.5, 9.4, 16, 12], [-45, 9.4, 18, 16]];
wall=2.7; fit=0.35; slide=0.25; roof=1.8; headroom=2.0;
knob_pattern="fluted"; // [fluted,diagonal,smooth]
bezel_shape="rounded"; // [rounded,cloud,bubble]
bezel_corner=5.7;
bezel_badge="none"; // [none,blank,engraved]
bezel_label="";
bezel_press=.1;
knob_shape="cylinder"; // [cylinder,tapered,mushroom,pedal,pointer,metal_cap,slotted,chicken,amp_skirt,knurled_barrel,graduated,mw_fine_knurl,mw_hex_nut,mw_mini_chicken_head,mw_6_flute_synth,mw_tapered_turret,mw_two_tier_step,mw_8_point_star,mw_12_tooth_cog,mw_asymmetric_d_cut,mw_octa_faceted_crown]
knob_mark="none"; // [none,side_tab,side_groove,side_empty,triangle,dot,top_disc,radial_line,top_ridge,top_dots]
knob_mount="cap";
show_keys=false;
show_panel=false;
show_ports=false;
knob_wall=1.35;
knob_extra=0.95;
knob_fit=-0.15;
grille_style="perforated"; // [closed,mesh,perforated,pip,bezel]
grille_pitch=4.2;
grille_opening=3.0;
/* [Hidden] */
e=0.02; $fn=48;
pip=grille_style=="pip";
floor_h=pip?3.8:2.0;
W=body_w+2*(wall+fit); D=body_d+2*(wall+fit); cy=body_d/2;
base=max(floor_h+.55,foot_h+.9); deck=base+body_h+0.25;
plate=1.4; ledge=deck+plate;
knob_socket="profile"; // [profile,encoder,master]
reference_socket=knob_socket!="profile";
bore_d=reference_socket?(knob_socket=="master"?6.13:6.17)+(knob_fit+.15):knob_d+knob_fit;
bore_h=knob_h;
cap_h=bore_h+knob_extra;
cap_d=reference_socket?13+2*(knob_wall-1.35):bore_d+2*knob_wall;
mark_raise=knob_mark=="top_ridge" || knob_mark=="top_dots"?.65:0;
insert_z=max(ledge,base+body_h+key_h+.35);
insert_h=1.4;
insert_pin=1.02;
panel_top=max(ledge+4.4,base+body_h+cap_h+mark_raise+headroom,base+body_h+button_h+headroom,insert_z+insert_h+headroom)+roof;
bw=glass[0]+4; bh=glass[1]+4;
lid_wall=1.55;
lid_catch_y=[32,57];
module box(x,y,z,w,d,h){translate([x-w/2,y-d/2,z])cube([w,d,h]);}
module rounded(w,d,r,z,h,x=0,y=cy){
 translate([x,y,z]) linear_extrude(h) offset(r=r) square([w-2*r,d-2*r],center=true);
}
// Round the exposed horizontal perimeter while leaving the middle of the wall full size.
module soft_rounded(w,d,r,z,h,x=0,y=cy,edge=.45){
 a=min(edge,h/3);
 hull(){
  rounded(w-2*a,d-2*a,max(.1,r-a),z,.01,x,y);
  rounded(w,d,r,z+a,h-2*a,x,y);
  rounded(w-2*a,d-2*a,max(.1,r-a),z+h-.01,.01,x,y);
 }
}
module footprint(z,h){soft_rounded(W,D,corner+wall+fit,z,h);}
module ports(z,h){box(port_x,body_d+1,z,port_w,10,h);}
module speaker_circle(d,z,h){translate([speaker[0],speaker[1],z])cylinder(d=d,h=h);}
function foot_diameter(i)=is_list(foot_d)?foot_d[i]:foot_d;
// Local X points inward at each long-edge clip.
module long_edge_sites(){
 for(x=[-55,0,55])translate([x,-fit-wall*.45,0])rotate([0,0,90])children();
 for(x=[23,43,63])translate([x,body_d+fit+wall*.45,0])rotate([0,0,-90])children();
}
module long_edge_socket(){
 box(0,0,deck-5,wall*.66,9+2*slide,6);
 // Enlarge the entrance toward the case interior and along the edge.
 hull(){
  box(0,0,deck-.75,wall*.66,9+2*slide,e);
  box(.1,0,deck,wall*.66+.2,9.9+2*slide,e);
 }
 box(wall*.47-.4,0,deck-4.1,1.4,7,1.65);
}
module long_edge_tab(){
 difference(){
  box(0,0,deck-4.4,wall*.42,8.6,4.5);
  // A rounded relief lets the stem flex toward the outer wall.
  translate([-wall*.13-1.05,0,deck-1.6])
   rotate([90,0,0])cylinder(r=1.05,h=9,center=true);
 }
 hull(){
  box(0,0,deck-4.2,.35,5,.2);
  box(wall*.31,0,deck-3.4,wall*.24,6,.5);
  box(wall*.12,0,deck-2.6,wall*.18,6,e);
 }
}
module sockets(){
 long_edge_sites()long_edge_socket();
 for(s=[-1,1],y=[14,32,57,79]) {
 box(s*(W/2-wall*.65),y,deck-5,wall*.78,9+2*slide,6);
 box(s*(W/2-.4),y,deck-4.1,1.4,7,2.0);
}}
module tray(){
 difference(){
  union(){
   difference(){
    footprint(0,deck);
    rounded(body_w+2*fit,body_d+2*fit,corner+fit,floor_h,deck);
    ports(base+port_bottom,deck);
    for(i=[0:len(feet)-1])translate([feet[i][0],feet[i][1],base-foot_h-e])
     cylinder(d=foot_diameter(i)+2*fit,h=floor_h+1);
    speaker_circle(speaker[2]+2*slide,-e,floor_h+2*e);
    if(pip)translate([speaker[0],speaker[1],2.05])
     cylinder(d1=speaker[2]+2*slide,d2=speaker[2]+3.6+2*slide,h=1.8);
    else speaker_circle(speaker[2]+3.6+2*slide,floor_h-.8,.8+e);
   }
   // Small support pads on solid lands, clear of the rubber feet and speaker.
   for(x=[-37,37],y=[13,body_d-13])box(x,y,floor_h-e,11,8,base-floor_h+e);
  }
  sockets();
 }
}
module snap_tabs(){
 long_edge_sites()long_edge_tab();
 for(s=[-1,1],y=[14,32,57,79]){
 box(s*(W/2-wall*.65),y,deck-4.4,wall*.70,8.6,4.5);
 hull(){box(s*(W/2-wall*.65),y,deck-4.2,.35,5,.2);
 box(s*(W/2-wall*.18),y,deck-3.4,.65,6,.65);}
}}
module lid_pockets(){
 for(s=[-1,1],y=lid_catch_y)
  box(s*(W/2-.12),y,deck+.25,1.5,8.4,.74);
}
module keyboard_ribs(z,w,h){
 for(s=[-1,1])
  rounded(keyboard[2]-14+w,w,w*.49,z,h,keyboard[0],keyboard[1]+s*(keyboard[3]/2+1.58));
}
module keyboard_pins(z,d1,d2,h){
 for(s=[-1,1],v=[-.28,.28])
  translate([keyboard[0]+s*(keyboard[2]/2+2.8),keyboard[1]+v*keyboard[3],z])
   cylinder(d1=d1,d2=d2,h=h,$fn=32);
}
module frame(){
 difference(){
  footprint(deck,plate);
  rounded(keyboard[2]+1.2,keyboard[3]+1.2,6.3,deck-e,plate+1,keyboard[0],keyboard[1]);
  rounded(glass[0]+.8,glass[1]+.8,5.5,deck-e,3,screen[0],screen[1]);
  for(p=knobs)translate([p[0],p[1],deck-e])cylinder(d=cap_d+2.95,h=3);
  for(b=buttons)rounded(b[2]+1,b[3]+1,b[4],deck-e,3,b[0],b[1]);
  lid_pockets();
  keyboard_pins(deck-e,2,2,plate+2*e);
  keyboard_ribs(ledge-.68,1.48,.68+e);
 }
 snap_tabs();
}
module keyboard_insert(){
 notch_y=keyboard[1]-(keyboard[3]+4.4)/2-3;
 difference(){
  union(){
   soft_rounded(keyboard[2]+8.1,keyboard[3]+4.4,7.5,insert_z,insert_h,keyboard[0],keyboard[1],.35);
   keyboard_pins(ledge-insert_pin,1.6,2.18-1.4*bezel_press,
                 insert_z-ledge+insert_pin+e);
   keyboard_ribs(ledge-.5,1.08,insert_z-ledge+.5+e);
  }
  // Fingernail access at the front edge, clear of the keys.
  translate([keyboard[0],notch_y,ledge-.5-e])
   scale([1.9,1,1])cylinder(r=4,h=insert_z+insert_h-ledge+.5+2*e,$fn=36);
  hull(){
   translate([keyboard[0],notch_y,insert_z-e])
    scale([1.55,1,1])cylinder(r=4.95,h=e,$fn=36);
   translate([keyboard[0],notch_y,insert_z+.7])
    scale([1.55,1,1])cylinder(r=4,h=e,$fn=36);
  }
  // Shallow underside chamfer for a fingernail at the existing opening.
  translate([keyboard[0],keyboard[1]-(keyboard[3]+4.4)/2-3,insert_z-e])
   scale([1.9,1,1])cylinder(r1=4.65,r2=4,h=.45+e,$fn=36);
 }
}
module lid(){
 top=panel_top;
 outer=slide+lid_wall;
 bottom=ledge-3.0;
 difference(){
  soft_rounded(W+2*outer,D+2*outer,corner+wall+fit+outer,bottom,top-bottom);
  rounded(W+2*slide,D+2*slide,corner+wall+fit+slide,bottom-e,top-roof-bottom+e);
  // Leave the rear cover accessible even with the deeper skirt.
  box(port_x,body_d+fit+wall+1, bottom-e,port_w+3.5,8,deck-bottom+.15);
 }
 // The continuous skirt flexes across the straight sides.
 for(s=[-1,1],y=lid_catch_y){
  hull(){
   box(s*(W/2+slide+.21),y,deck+.12,.7,7.1,.12);
   box(s*(W/2-.04),y,deck+.57,.28,7.1,.15);
   box(s*(W/2+slide+.21),y,deck+1.12,.7,7.1,.12);
  }
  // A shallow external grip identifies the release point.
  hull(){
   box(s*(W/2+outer-.14),y,ledge-1.54,.32,6,.12);
   box(s*(W/2+outer+.35),y,ledge-.89,.8,6,.25);
   box(s*(W/2+outer-.14),y,ledge-.18,.32,6,.12);
  }
 }
 // Interior stops bear on the fixed faceplate, not on the controls.
 for(x=[-W/2+wall/2,W/2-wall/2],y=[14,32,57,79])
  translate([x,y,ledge])cylinder(d=1.5,h=top-roof-ledge+e);
}
module bezel_flange(h){
 if(bezel_shape=="bubble") hull(){
  rounded(bw,bh,bezel_corner,0,1.12,0,0);
  rounded(bw-1.7,bh-1.7,max(.7,bezel_corner-.7),h-.1,.1,0,0);
 }
 else difference(){
  rounded(bw,bh,bezel_corner,0,h,0,0);
  if(bezel_shape=="cloud"){
   for(s=[-1,1],p=[-.245,0,.245]){
    translate([p*bw,s*(bh/2+3.4),-e])cylinder(r=4.35,h=h+2*e);
    translate([s*(bw/2+3.4),p*bh,-e])cylinder(r=4.35,h=h+2*e);
   }
  }
 }
}
module bezel(){
 // The raised flange changes style without changing the press-fit shoulder.
 h=bezel_shape=="bubble"?2.05:1.15;
 badge_y=-bh/2+.4;
 translate([screen[0],screen[1],ledge])difference(){
  union(){
   bezel_flange(h);
   if(bezel_badge!="none")rounded(23,7,2.5,0,h,0,badge_y);
   rounded(glass[0]+.8-2*bezel_press,glass[1]+.8-2*bezel_press,5.5,-1.02,1.08,0,0);
   for(s=[-1,1],y=[-8,8]){
    x=s*((glass[0]+.8)/2-bezel_press-.22);
    translate([x,y,-.97])cylinder(r1=.19,r2=.34,h=.92,$fn=22);
   }
  }
  rounded(display[0]+1.4,display[1]+1.4,1.3,-1.04,h+1.1,0,0);
  if(bezel_badge=="engraved" && len(bezel_label)>0)
   translate([0,badge_y,h-.43])linear_extrude(.45)
    text(bezel_label,size=3.25,font="Liberation Mono:style=Bold",halign="center",valign="center");
 }
}
function rect_gap(p,x,y,w,d)=norm([max(0,abs(p[0]-x)-w/2),max(0,abs(p[1]-y)-d/2)]);
pair_gap=min([for(i=[0:len(knobs)-2],j=[i+1:len(knobs)-1]) norm(knobs[i]-knobs[j])]);
neighbor_gap=min(concat(
 [for(p=knobs)rect_gap(p,screen[0],screen[1]-1.55,bw,bh+3.1)],
 [for(p=knobs,b=buttons)rect_gap(p,b[0],b[1],b[2],b[3])],
 [for(p=knobs)rect_gap(p,keyboard[0],keyboard[1],keyboard[2]+8.1,keyboard[3]+4.4)],
 [for(p=knobs)min(body_w/2-abs(p[0]),p[1],body_d-p[1])]));
sweep_r=min(pair_gap/2-.8,neighbor_gap-.8);
low_r=min(sweep_r,cap_d/2+1.02);

module sweep_limit(extra=0){
 // The bottom band passes the fixed front. Above the front the full sweep is available.
 assert(low_r-extra>cap_d/2-.05,"Knob is too wide for the control spacing in this profile.");
 union(){
  cylinder(r=low_r-extra,h=2.05);
  translate([0,0,2.05-e])cylinder(r1=low_r-extra,r2=sweep_r-extra,h=.8);
  translate([0,0,2.82])cylinder(r=sweep_r-extra,h=cap_h+1);
 }
}
module knob_outer(){
 r=cap_d/2;
 if(knob_shape=="mw_hex_nut") cylinder(r=r,h=cap_h,$fn=6);
 else if(knob_shape=="mw_octa_faceted_crown"){
  cylinder(r=r,h=cap_h*.72,$fn=8);
  translate([0,0,cap_h*.72-e])cylinder(r1=r,r2=r*.84,h=cap_h*.28+e,$fn=8);
 }
 else if(knob_shape=="mw_asymmetric_d_cut")
  difference(){cylinder(r=r,h=cap_h);translate([r*.83,-r,-e])cube([r,2*r,cap_h+2*e]);}
 else if(knob_shape=="mw_6_flute_synth")
  difference(){
   cylinder(r=r,h=cap_h);
   for(a=[0:60:300])rotate(a)translate([r*1.23,0,-e])cylinder(r=r*.38,h=cap_h+2*e);
  }
 else if(knob_shape=="mw_8_point_star" || knob_shape=="mw_fine_knurl" || knob_shape=="mw_12_tooth_cog"){
  cog=knob_shape=="mw_12_tooth_cog";
  n=cog?12:knob_shape=="mw_fine_knurl"?48:8;
  steps=cog?4:2;
  linear_extrude(cap_h)polygon([for(i=[0:n*steps-1])
   let(a=360*i/(n*steps), rad=i%steps<(cog?2:1)?r:r*(n==48?.96:.86))
   [rad*cos(a),rad*sin(a)]]);
 }
 else if(knob_shape=="mw_two_tier_step"){
  cylinder(r=r,h=cap_h*.42);
  cylinder(r=r*.86,h=cap_h);
 }
 else if(knob_shape=="mw_tapered_turret")
  cylinder(r1=r,r2=r*.84,h=cap_h);
 else if(knob_shape=="chicken" || knob_shape=="mw_mini_chicken_head"){
  // Round skirt, narrow rear heel and a swept, raised pointer.
  head=max(2.23,r*.76);
  tip=min(r*1.28,sweep_r-1.08);
  rotate_extrude()polygon([[0,0],[r+.42,0],[r+.6,cap_h*.14],[r+.29,cap_h*.29],[r*.86,cap_h*.47],[0,cap_h*.47]]);
  hull(){
   translate([0,0,cap_h*.23])cylinder(r=r+.03,h=.16);
   translate([0,r*.13,cap_h*.68])cylinder(r=head,h=cap_h*.32);
   translate([0,-tip*.96,cap_h*.64])cylinder(r=.9,h=.2);
   translate([0,-tip,cap_h-.14])cylinder(r=.84,h=.14);
   translate([0,-r*.44,cap_h-.13])cylinder(r=r*.45,h=.13);
  }
 }
 else if(knob_shape=="pointer")
  hull(){
   cylinder(r=r+.12,h=cap_h*.16);
   translate([0,-r*.36,cap_h*.48])cylinder(r=r*.72,h=cap_h*.2);
   translate([0,-r*.20,cap_h*.86])cylinder(r=max(2.3,r*.77),h=cap_h*.14);
   translate([0,r*.32,cap_h*.87])cylinder(r=r*.52,h=cap_h*.13);
  }
 else
  rotate_extrude()polygon(concat([[0,0]],
   knob_shape=="metal_cap"?[[r+.38,0],[r+.38,cap_h*.22],[r,cap_h*.36],[r,cap_h*.86],[r-.42,cap_h]]:
   knob_shape=="slotted"?[[r+.22,0],[r+.22,cap_h*.72],[r-.45,cap_h]]:
   knob_shape=="amp_skirt" || knob_shape=="graduated"?[[r+.95,0],[r+.95,cap_h*.13],[r,cap_h*.38],[r,cap_h*.91],[r-.24,cap_h]]:
   knob_shape=="knurled_barrel"?[[r-.16,0],[r+.30,cap_h*.12],[r+.30,cap_h*.87],[r-.34,cap_h]]:
   knob_shape=="mushroom"?[[r,0],[r,cap_h*.35],[r+.85,cap_h*.72],[r+.85,cap_h*.86],[r+.18,cap_h]]:
   knob_shape=="tapered"?[[r,0],[r,cap_h*.38],[r*.88,cap_h]]:
   knob_shape=="pedal"?[[r+.7,0],[r+.7,cap_h*.27],[r,cap_h*.4],[r,cap_h]]:
   [[r,0],[r,cap_h]],[[0,cap_h]]));
}
module knob_blank(){
 intersection(){
  knob_outer();
  sweep_limit(knob_mark=="side_tab"?.28:0);
 }
}
module side_slot(){
 box(0,-sweep_r/2,cap_h*.43,1.35,sweep_r+.5,cap_h*.37);
}
module side_mark(insert=false){
 r=cap_d/2;
 difference(){
  intersection(){
   side_slot();
   if(knob_mark=="side_tab")intersection(){
    scale([1+.43/r,1+.43/r,1])knob_blank();
    sweep_limit();
   }
   else if(insert)scale([1-.15/r,1-.15/r,1])knob_blank();
   else cylinder(r=sweep_r+.6,h=cap_h);
  }
  inset=knob_mark=="side_empty"?.36:knob_mark=="side_tab"?.3:.38;
  scale([1-inset/r,1-inset/r,1])knob_blank();
 }
}
module top_mark(){
 r=cap_d/2;
 translate([0,0,cap_h-.38]){
  if(knob_mark=="top_disc")cylinder(r=r*.63,h=.38,$fn=48);
  if(knob_mark=="radial_line")box(0,-r*.59,0,.72,r*.57,.38);
 }
 translate([0,-r*.47,cap_h-.38]){
  if(knob_mark=="triangle")linear_extrude(.38)
   polygon([[-1.1,.7],[1.1,.7],[0,-1.05]]);
  if(knob_mark=="dot")cylinder(d=1.6,h=.38,$fn=26);
  if(knob_mark=="top_ridge")hull()for(y=[-.65,.65])translate([0,y,0])
   cylinder(d=1.25,h=.38+mark_raise,$fn=24);
  if(knob_mark=="top_dots")for(x=[-1.5,0,1.5])translate([x,0,0])
   cylinder(d=.94,h=.38+mark_raise,$fn=24);
 }
}
module marker(insert=false){
 if(knob_mark=="side_tab" || knob_mark=="side_groove")side_mark(insert);
 if(knob_mark=="side_empty" && !insert)side_mark();
 if(knob_mark!="none" && knob_mark!="side_tab" && knob_mark!="side_groove" && knob_mark!="side_empty")top_mark();
}
module knob_bore(){
 translate([0,0,-e])intersection(){
  cylinder(d=bore_d,h=bore_h+e);

 }
}
module knob(){
 difference(){
  knob_blank();
  knob_bore();
  marker();
  if(knob_shape=="slotted" && knob_mark!="top_disc")box(0,cap_d*.36,cap_h-.21,cap_d*.58,1.25,.24);
  if(knob_shape=="graduated")for(a=[0:30:330])rotate([0,0,a])
   if(knob_mark!="radial_line" || a!=0)box(0,-cap_d*.43,cap_h-.23,.48,.54,.26);
  teeth=knob_shape=="knurled_barrel"?36:knob_shape=="metal_cap"?22:18;
  radius=cap_d/2+(knob_shape=="chicken"?.58:knob_shape=="knurled_barrel"?.32:.07);
  flute_h=knob_shape=="chicken"?cap_h*.22:cap_h-.75;
  if(knob_shape[0]!="m" || knob_shape[1]!="w")if(knob_pattern!="smooth")for(i=[0:teeth-1])
   if((knob_mark!="side_tab" && knob_mark!="side_groove" && knob_mark!="side_empty")
      || min(i,teeth-i)>1)
    rotate([0,0,i*360/teeth])translate([0,-radius,-e])
     rotate([0,knob_pattern=="diagonal"?10:0,0])cylinder(d=teeth==36?.58:.72,h=flute_h);

 }
 if(knob_mount=="cap" && !reference_socket)for(a=[60:120:300])rotate([0,0,a])
  translate([bore_d/2+.02,0,.8])cylinder(d=.48,h=bore_h*.55);
}
module grille_holes(half=false){
 limit=speaker[2]/2-(half?4.5:0)-grille_opening*.72-1.2;
 n=max(0,floor(limit/grille_pitch));
 if(grille_style!="closed")for(i=[-n:n],j=[-n:n])
  if(norm([i,j])*grille_pitch<=limit && (!half || j>0))
   translate([i*grille_pitch,j*grille_pitch,-e])
    if(grille_style=="mesh")box(0,0,0,grille_opening,grille_opening,floor_h+1);
    else cylinder(d=grille_opening,h=floor_h+1,$fn=20);
}
module pip_grille(){
 // An opposed pair of 45-degree shoulders captures the shutter after printing.
 r=speaker[2]/2-3.55;
 tooth=[[r-.82,0],[r-.82,.3],[r,1.12],[r-.96,2.08]];
 translate([speaker[0],speaker[1],0]){
  difference(){
   union(){
    cylinder(d=speaker[2]-.16,h=2.14);
    translate([0,0,2.12])cylinder(d1=speaker[2]-.16,d2=speaker[2]+3.02,h=1.61);
   }
   rotate_extrude()polygon(concat([[0,-e]],
    [for(p=tooth) [p[0]+slide+(p[1]==0?.18:0),p[1]-(p[1]==0?e:0)]],
    [[r-.96+slide,4],[0,4]]));
  }
  // Half-disc bridge above the shutter. Rotate 180 degrees to close the path.
  intersection(){
   translate([0,0,2.56])cylinder(r=r-.96+slide+.65,h=1.17);
   box(0,-r/2,2.56,2*r,r,1.17);
  }
  difference(){
   rotate_extrude()polygon(concat([[0,0]],tooth,[[0,2.08]]));
   grille_holes(true);
   // Asymmetric recessed slot indicates the shutter angle and accepts a flat tool.
   box(0,-1,-e,11,2.2,.85);
   box(0,1.7,-e,2.2,4,.85);
  }
 }
}
module grille(){if(pip)pip_grille();else
 // The flange is captured inside the tray when the FM-1 is fitted.
 translate([speaker[0],speaker[1],0])difference(){
  union(){
   cylinder(d=speaker[2]+2*slide-.15,h=floor_h-.7);
   translate([0,0,floor_h-.75])cylinder(d=speaker[2]+3.2,h=.7);
  }
  if(grille_style=="bezel")cylinder(d=speaker[2]-2.65,h=floor_h+1);
  else grille_holes();
 }
}
module port_cover(){
 rear=body_d+fit+wall;
 bottom=base+port_bottom;
 top=deck-.59;
 cover_h=top-bottom+.75;
 // Flat outside face and a low pull tab below the opening.
 translate([port_x,rear+1.55,bottom-.75+cover_h/2])
  rotate([90,0,0])soft_rounded(port_w+2.6,cover_h,1.55,0,1.55,0,0,.35);
 difference(){
  translate([port_x,rear+1.55,bottom-1.25])
   rotate([90,0,0])rounded(15,4,1.6,0,1.55,0,0);
  translate([port_x,rear+.65,bottom-3.23])
   rotate([90,0,0])rounded(9,2.5,1,0,.65+e,0,0);
 }
 // The three-sided rim locates the cover inside the rear wall.
 rim_w=port_w-2*slide;
 box(port_x,rear-.72,bottom+slide,rim_w,1.64,1.2);
 for(s=[-1,1]){
  x=port_x+s*(rim_w/2-.6);
  box(x,rear-.72,bottom+slide,1.2,1.64,top-bottom-slide-1.1);
  for(z=[bottom+3.2,top-3.2])hull(){
   box(x,rear-.72,z,1.2,1.55,1.3);
   box(port_x+s*(port_w/2-.16),rear-.7,z+.25,.52,.45,.8);
  }
 }
}
module port_recess(i,depth) {
 p=port_plugs[i];
 translate([p[0],body_d+.1,base+p[1]])rotate([90,0,0])
 if(i==2)hull()for(s=[-1,1])translate([s*2.7,0,0])cylinder(d=3.4,h=depth,$fn=24);
 else cylinder(d=i==3?5.6:i==0?4.2:3.7,h=depth,$fn=32);
}
module device(){
 difference(){rounded(body_w,body_d,corner,base,body_h);
 for(i=[0:len(port_plugs)-1])port_recess(i,2);
 // Shallow speaker detail on the preview device, visible through the open bezel.
 translate([speaker[0],speaker[1],base-e])
 for(a=[0:60:300],r=[speaker[2]*.21,speaker[2]*.33])
  rotate([0,0,a])box(0,r,0,speaker[2]*.13,1.4,.62);
 }
 for(i=[0:len(feet)-1])translate([feet[i][0],feet[i][1],base-foot_h])cylinder(d=foot_diameter(i),h=foot_h+e);
 if(knob_mount=="cap")for(p=knobs)translate([p[0],p[1],base+body_h])cylinder(d=knob_d,h=knob_h);
 for(i=[0:15])rounded(7.5,14,3.4,base+body_h-e,key_h+e,
 keyboard[0]+(i-7.5)*keyboard[2]/16.3,keyboard[1]-keyboard[3]*.24);
 for(i=[.5,1.5,2.5,4.5,5.5,7.5,8.5,9.5,11.5,12.5,14.5])
 rounded(7.5,14,3.4,base+body_h-e,key_h+e,
 keyboard[0]+(i-7.5)*keyboard[2]/16.3,keyboard[1]+keyboard[3]*.24);
 for(j=[0:len(buttons)-1]) let(b=buttons[j],cols=j==0?2:6,rows=j==0?1:2)
  for(i=[0:cols-1],r=[0:rows-1]) box(b[0]+(i-(cols-1)/2)*b[2]/cols,b[1]+(r-(rows-1)/2)*b[3]/rows,
  base+body_h,b[2]/cols*.8,b[3]/rows*.75,button_h);
}
module snap_sample(){box(W/2-2,14.1,deck-6,10.2,18.3,12);}
if(part=="front_tray_sample")intersection(){tray();box(0,0,deck-6,18.3,10.2,12);}
else if(part=="front_frame_sample")intersection(){frame();box(0,0,deck-6,18.3,10.2,12);}
else if(part=="rear_tray_sample")intersection(){tray();box(43,body_d,deck-6,18.3,10.2,12);}
else if(part=="rear_frame_sample")intersection(){frame();box(43,body_d,deck-6,18.3,10.2,12);}
else if(part=="tray_sample")intersection(){tray();snap_sample();}
else if(part=="frame_sample")intersection(){frame();snap_sample();}
else if(part=="rail_sample")intersection(){frame();box(screen[0],screen[1],deck-1,bw+7,bh+6,8);}
else if(part=="port_sample")intersection(){tray();box(port_x,body_d,0,port_w+12,12,deck+1);}
else if(part=="corner_sample")intersection(){tray();box(-body_w/2+16,13,-1,40,32,deck+2);}
else if(part=="lid_sample")intersection(){lid();box(W/2,lid_catch_y[1],ledge-3-e,10,18,20);}
else if(part=="lid_rail_sample")intersection(){frame();box(W/2,lid_catch_y[1],deck-.1,10,18,8);}
else if(part=="speaker_sample")intersection(){tray();speaker_circle(speaker[2]+8,-1,floor_h+1.01);}
else if(part=="tray")tray();else if(part=="frame")frame();else if(part=="keyboard_insert")keyboard_insert();
else if(part=="transport_lid")lid();else if(part=="bezel")bezel();else if(part=="knob")knob();else if(part=="knob_marker")marker(true);else if(part=="knob_mono"){knob();marker(true);}
else if(part=="port_cover")port_cover();else if(part=="grille")grille();else if(part=="device")device();
else if(part=="port_visual")
 for(i=[0:len(port_plugs)-1])intersection(){
  port_recess(i,2);box(port_x,body_d-1.69,base,port_w+5,.1,body_h);
 }
else if(part=="screen_glass")rounded(display[0],display[1],1,base+body_h,.18,screen[0],screen[1]);
else if(part=="assembly"){color("DimGray")tray();color("SlateGray")frame();color("Wheat")bezel();color("DarkSeaGreen")grille();
 for(p=knobs)translate([p[0],p[1],base+body_h]){color("Coral")knob();color("Ivory")marker(true);}
 if(show_keys)color("#84aba0")keyboard_insert(); if(show_panel)color("#6e9592")lid(); if(show_ports)color("#84aba0")port_cover(); %device();}
