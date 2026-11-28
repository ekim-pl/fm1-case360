// FM-1 Case 360. Millimetres. X centred, Y from keyboard to ports, Z from table.
// Default hardware dimensions for direct Customizer use; generator loads profile.json.
part="assembly"; // [assembly,tray,frame,keyboard_insert,transport_lid,port_cover,bezel,grille,knob,knob_marker,tilt_stand,tilt_foot,phone_drawer,drawer_stop,device]
body_w=161.5;
body_d=96.5;
body_h=18.7;
corner=9.0;
foot_h=2.9;
foot_d=13.6;
feet=[[-67.8, 14.1], [67.8, 14.1], [-67.8, 82.6], [67.8, 82.6]];
knobs=[[-67.3, 81.3], [-50.1, 81.3], [-67.3, 64.3], [-50.1, 64.3], [10.3, 81.3], [28.5, 81.3], [46.8, 81.3], [65.0, 81.3]];
knob_d=8.1;
master_bore_d=6.13;
encoder_bore_d=6.17;
knob_h=7;
screen=[-19.9, 70.1];
glass=[38.4, 38.5];
display=[28.1, 28.1];
keyboard=[0.1, 23.6, 149.8, 35.6];
buttons=[[-58.9, 50.9, 25.1, 8.0, 1.6], [37.8, 58.5, 64.8, 22.8, 2.8]];
speaker=[-57.9, 34.0, 27.5];
port_x=-26.75;
port_w=53.5;
port_bottom=5.0;
key_h=1.4;
button_h=1.4;
port_plugs=[[-5.5, 9.4, 14, 13], [-18.2, 9.4, 12, 11], [-31.5, 9.4, 16, 12], [-45, 9.4, 18, 16]];
wall=2.7; fit=0.35; slide=0.25; roof=1.8;
headroom=5; // [1:.1:15]
lid_overlap=10; // [8:.1:15]
edge_radius=.7; // [.3:.05:1.5]
knob_pattern="fluted"; // [fluted,diagonal,knurled,smooth]
knurl_angle=40; // [20:1:60]
knob_texture_angle=10; // [5:1:25]
bezel_shape="rounded"; // [rounded,cloud,bubble]
bezel_corner=5.7;
bezel_badge="none"; // [none,blank,engraved]
bezel_label="";
bezel_press=.1;
knob_shape="cylinder"; // [cylinder,tapered,mushroom,pedal,pointer,metal_cap,slotted,chicken,amp_skirt,knurled_barrel,graduated,mw_fine_knurl,mw_hex_nut,mw_mini_chicken_head,mw_6_flute_synth,mw_tapered_turret,mw_two_tier_step,mw_8_point_star,mw_12_tooth_cog,mw_asymmetric_d_cut,mw_octa_faceted_crown]
knob_mark="none"; // [none,side_tab,side_groove,side_empty,triangle,dot,top_disc,radial_line,top_ridge,top_dots]
knob_mount="cap";
keyboard_cover="included"; // [included,omitted]
show_device=true;
show_keys=false;
show_panel=false;
show_ports=false;
tilt_feet="included"; // [included,print_in_place,omitted]
show_tilt=false;
phone_drawer="included"; // [included:Side slide,rear:Rear slide,omitted:Without drawer]
show_drawer=false;
show_drawer_lock=false;
drawer_stop_position=0; // [-1:Left,0:Center,1:Right]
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
bore_d=reference_socket?(knob_socket=="master"?master_bore_d:encoder_bore_d)+(knob_fit+.15):knob_d+knob_fit;
bore_h=knob_h;
cap_h=bore_h+knob_extra;
cap_d=reference_socket?13+2*(knob_wall-1.35):bore_d+2*knob_wall;
mark_raise=knob_mark=="top_ridge" || knob_mark=="top_dots"?.65:0;
insert_z=max(ledge,base+body_h+key_h+.35);
insert_h=1.8;
insert_pin=.95;
insert_pin_hole_d=3;
insert_pin_clearance=.175; // Radial clearance at the widest point.
keyboard_opening_extra=1.2;
insert_rail_width=1.96;
insert_rail_clearance=.25; // From each rail to the straight edge of the opening.
panel_top=max(ledge+4.4,base+body_h+cap_h+mark_raise+headroom,base+body_h+button_h+headroom,keyboard_cover=="included"?insert_z+insert_h+headroom:0)+roof;
lid_seam=ledge;
lid_bottom=lid_seam-lid_overlap/4;
lid_seat=1.35;
frame_inset=lid_seat+.15;
bw=glass[0]+4; bh=glass[1]+4;
bezel_depth=.65;
lid_wall=1.55;
port_top=deck-3.9;
port_center=(base+port_bottom+port_top)/2;
port_height=port_top-base-port_bottom;
port_radius=1.5;
port_cover_depth=min(1.95,wall-.55);
insert_d=keyboard[3]+7.0;
module box(x,y,z,w,d,h){translate([x-w/2,y-d/2,z])cube([w,d,h]);}
module rounded(w,d,r,z,h,x=0,y=cy){
 translate([x,y,z]) linear_extrude(h) offset(r=r) square([w-2*r,d-2*r],center=true);
}
// Quarter-round profiles, with square mating edges at the tray/frame seam.
module soft_rounded(w,d,r,z,h,x=0,y=cy,edge=edge_radius,lower=true,upper=true){
 a=min(edge,h*.48);
 hull(){
  for(i=[0:4]){
   dz=a*(1-cos(i*22.5));
   inset=a*(1-sin(i*22.5));
   if(lower)rounded(w-2*inset,d-2*inset,max(.1,r-inset),z+dz,.01,x,y);
   if(upper)rounded(w-2*inset,d-2*inset,max(.1,r-inset),z+h-dz-.01,.01,x,y);
  }
  if(!lower)rounded(w,d,r,z,.01,x,y);
  if(!upper)rounded(w,d,r,z+h-.01,.01,x,y);
 }
}
module footprint(z,h,lower=true){soft_rounded(W,D,corner+wall+fit,z,h,lower=lower,upper=!lower);}
module port_profile(y,depth,clearance=0,edge=0){
 translate([port_x,y,port_center])rotate([90,0,0])
  if(edge>0)soft_rounded(port_w-2*clearance,port_height-2*clearance,port_radius-clearance,0,depth,0,0,edge,true,false);
  else rounded(port_w-2*clearance,port_height-2*clearance,port_radius-clearance,0,depth,0,0);
}
module speaker_circle(d,z,h){translate([speaker[0],speaker[1],z])cylinder(d=d,h=h);}
bayonet_r=speaker[2]/2+slide;
bayonet_lug_r=bayonet_r+1.35;
bayonet_flange_r=bayonet_r+.85;
bayonet_angles=[90,210,330];
bayonet_turn=90;
bayonet_lug_half=6;
bayonet_lip=.9;
bayonet_flange_h=1.0;

module speaker_sector(a,angle,r,z,h,inner=0){
 translate([speaker[0],speaker[1],z])rotate([0,0,a])
  rotate_extrude(angle=angle,$fn=96)translate([inner,0])square([r-inner,h]);
}
module speaker_entry(z,h){
 speaker_circle(2*bayonet_r,z,h);
 for(a=bayonet_angles)
  speaker_sector(a-9,18,bayonet_lug_r+slide,z,h);
}
module speaker_access(z,h){
 if(pip)speaker_circle(speaker[2]+2*slide,z,h);
 else {
  speaker_entry(z,h);
  speaker_circle(2*(bayonet_flange_r+slide),z,h);
 }
}
function foot_diameter(i)=is_list(foot_d)?foot_d[i]:foot_d;
short_edge_clip_y=[14,30,46.5,63,79];
rear_straight_end=body_w/2-corner;
rear_clip_spans=[[-rear_straight_end,port_x-port_w/2,2],
                [port_x+port_w/2,rear_straight_end,4]];
function rear_clip_pitch(span)=(span[1]-span[0])/span[2];
function rear_clip_x(span,i)=span[0]+(i+.5)*rear_clip_pitch(span);
rear_sample_x=rear_clip_x(rear_clip_spans[1],2);
// Local X points inward at each long-edge clip.
module long_edge_sites(){
 for(x=[-60:20:60])translate([x,-fit,0])rotate([0,0,90])children();
 for(span=rear_clip_spans){
  pitch=rear_clip_pitch(span);
  // Keep a strip of wall between socket mouths even on the narrow port side.
  assert(pitch>1,"No room for rear clips beside the ports");
  for(i=[0:span[2]-1])
   translate([rear_clip_x(span,i),body_d+fit,0])
    rotate([0,0,-90])scale([1,min(1,(pitch-1)/(9.9+2*slide)),1])children();
 }
}
module long_edge_socket(){
 // The catch leaves at least 0.8 mm of exterior skin at the minimum wall.
 box(-wall*.19,0,deck-4.65,wall*.44,8.9,4.7);
 box(-wall*.46,0,deck-4.5,wall*.28,6.4,1.87);
 // Close-fitting shoulder takes lateral load off the spring.
 hull(){
  box(-wall*.21,0,deck-1,wall*.48,8.9,e);
  box(-wall*.21,0,deck,wall*.52,9.2,e);
 }
}
module long_edge_tab(){
 box(-wall*.23,0,deck-1,wall*.39,8.6,1.1);
 box(-wall*.22,0,deck-4.4,wall*.28,8.6,4.5);
 hull(){
  box(-wall*.26,0,deck-4.4,wall*.15,5,.2);
  box(-wall*.42,0,deck-3.43,wall*.27,6,.67);
 }
}
module sockets(){
 long_edge_sites()long_edge_socket();
 for(s=[-1,1],y=short_edge_clip_y) {
 box(s*(W/2-(wall+.08+1.15)/2),y,deck-5,wall+.08-1.15,9+2*slide,6);
 // Leave 0.8 mm of outside wall behind the tooth recess.
 box(s*(W/2-.975),y,deck-4.1,.35+2*e,7,2.0);
}}
tilt_pip=tilt_feet=="print_in_place";
drawer_enabled=tilt_feet!="omitted" && phone_drawer!="omitted";
drawer_rear_slide=phone_drawer=="rear";
tilt_base=12.8;
drawer_base=20.8;
tilt_pivot_x=body_w/2-22;
// Shift the longer feet rearward to keep their folded tips clear of the speaker.
tilt_pivot_y=body_d-(drawer_enabled?9:12);
tilt_pivot_z=drawer_enabled?-9.9:-8.4;
tilt_toe=drawer_enabled?36.5:25;
tilt_pocket_front=tilt_pivot_y-tilt_toe-(drawer_enabled?1.1:4);
tilt_contact_y=-wall-fit+4;
tilt_angle=atan((tilt_toe-tilt_pivot_z-(drawer_enabled?drawer_base:tilt_base))/(tilt_pivot_y-tilt_contact_y));
tilt_foot_w=9.6;
tilt_pin_d=3.3;
tilt_print_pin_r=1.35;
tilt_axial_gap=tilt_pip?max(slide,.40):slide;
tilt_print_bore_r=tilt_print_pin_r+tilt_axial_gap;
tilt_detent_y=2.15;
tilt_detent_z=2.15;
tilt_spring_lower=2.08;
tilt_spring_upper=3.55;
tilt_spring_thickness=1.25;
tilt_stop_y=-3;
tilt_stop_z=5.3;

module tilt_pin(x,y,z,length){
 translate([x,y,z])rotate([0,90,0])cylinder(d=tilt_pin_d,h=length,center=true);
}
module tilt_foot(){
 slope=tan(tilt_angle);
 difference(){
  rotate([90,0,90])linear_extrude(tilt_foot_w,center=true)
   polygon([[-tilt_toe-3*slope,-3],[-tilt_toe+3*slope,3],[2,3],[6.8,3],
            [6.8,-2.45],[2,-3]]);
  if(tilt_pip)
   rotate([90,0,90])linear_extrude(tilt_foot_w+2*e,center=true)
    hull(){
     circle(r=tilt_print_bore_r);
     translate([0,sqrt(2)*tilt_print_bore_r-.06])circle(r=.06,$fn=12);
    }
  else tilt_pin(0,0,0,tilt_foot_w+2*e);
  for(z=[-tilt_detent_z,tilt_detent_z])
   translate([tilt_foot_w/2+.30,tilt_detent_y,z])sphere(r=.95,$fn=32);
 }
}
module tilt_detent_tip(x){
 inner=x+tilt_foot_w/2+tilt_axial_gap;
 intersection(){
  translate([inner+.18,tilt_pivot_y+tilt_detent_y,tilt_pivot_z+tilt_detent_z])sphere(r=.83,$fn=32);
  box(inner,tilt_pivot_y+tilt_detent_y,tilt_pivot_z+tilt_spring_lower,3,3,1.1);
 }
}

module tilt_spring_clearance(x){
 inner=x+tilt_foot_w/2+tilt_axial_gap;
 relief=2.45;
 y=tilt_pivot_y-2.8;
 length=12.8;
 z=tilt_pivot_z;
 // An inner leaf remains rooted at the forward end of the cheek.
 box(inner+(relief+tilt_spring_thickness)/2,y,z+tilt_spring_lower-e,
     relief-tilt_spring_thickness,length,tilt_spring_upper-tilt_spring_lower+2*e);
 box(inner+relief/2-e/2,y,z+tilt_spring_lower-.36,relief+e,length,.36+e);
 box(inner+relief/2-e/2,y,z+tilt_spring_upper-e,relief+e,length,.45+e);
 box(inner+relief/2-e/2,tilt_pivot_y+3.35,z+tilt_spring_lower-e,
     relief+e,.50,tilt_spring_upper-tilt_spring_lower+2*e);
}

stand_rim_h=6;
stand_rim_wall=1.75;
stand_outer=slide+stand_rim_wall;
stand_grip=.08; // Interference per side at four short friction ribs.

module stand_outline(z,h){
 rounded(W+2*stand_outer,D+2*stand_outer,corner+wall+fit+stand_outer,z,h);
}

module tilt_base_shell(){
 assert(tilt_pivot_x>=20 && tilt_pivot_y>32, "FM-1 profile too small for rear tilt feet");
 assert(tilt_pocket_front > speaker[1]+(speaker[2]+2*slide)/2 ||
        abs(abs(speaker[0])-tilt_pivot_x)>18+(speaker[2]+2*slide)/2,
        "Tilt foot pocket overlaps speaker opening");
 difference(){
  union(){
   difference(){
    stand_outline(-tilt_base,tilt_base);
    pocket_rear=tilt_pivot_y+10;
    for(s=[-1,1])box(s*tilt_pivot_x,(tilt_pocket_front+pocket_rear)/2,-tilt_base-e,
                      36,pocket_rear-tilt_pocket_front,tilt_base-.7+e);
   }
   for(s=[-1,1])let(x=s*tilt_pivot_x){
    box(x-tilt_foot_w/2-tilt_axial_gap-1.8,tilt_pivot_y,-tilt_base,3.6,17,tilt_base-.7+e);
    union(){
     difference(){
      box(x+tilt_foot_w/2+tilt_axial_gap+1.8,tilt_pivot_y-1.75,-tilt_base,3.6,20.5,tilt_base-.7+e);
      tilt_spring_clearance(x);
     }
     tilt_detent_tip(x);
    }
    if(tilt_pip)
     translate([x,tilt_pivot_y,tilt_pivot_z])rotate([0,90,0])
      cylinder(r=tilt_print_pin_r,h=tilt_foot_w+2*tilt_axial_gap+2*e,center=true);
    // The heel bears against this face at 90 degrees.
    stop_z=tilt_pivot_z+tilt_stop_z;
    box(x,tilt_pivot_y+tilt_stop_y-2,stop_z,9,4,-.7+e-stop_z);
   }
  }
  if(!tilt_pip)for(s=[-1,1]){
   x=s*tilt_pivot_x;
   tilt_pin(x,tilt_pivot_y,tilt_pivot_z,37);
   access_length=32;
   inner_face=x-s*(tilt_foot_w/2+tilt_axial_gap+3.6);
   // Feed the M3 x 22 screw from below, with room for its head and a hex key.
   box(inner_face-s*access_length/2,tilt_pivot_y,-tilt_base-e,
       access_length,12,tilt_base+e+tilt_pivot_z+5.5);
  }
 }
}
drawer_left=-W/2+1.675;
drawer_right=-drawer_left;
drawer_x=(drawer_left+drawer_right)/2;
drawer_width=drawer_right-drawer_left;
drawer_front=7.1;
drawer_rear=body_d-1.5;
drawer_y=(drawer_front+drawer_rear)/2;
drawer_depth=drawer_rear-drawer_front;
drawer_bottom=-18.5;
drawer_top=-15.3;
drawer_stop_offset=drawer_width/2-8.5;
drawer_stop_y=drawer_front+9;
drawer_stop_pin=4;
drawer_lip_w=3.2;
drawer_lip_y=drawer_front+drawer_lip_w/2;
rear_drawer_depth=min(91,body_d-5.5);
rear_drawer_front=drawer_rear-rear_drawer_depth;
// Keep a solid web between the guide channel and the full speaker opening.
speaker_access_r=pip?bayonet_r:bayonet_lug_r+slide;
rear_drawer_width=min(88,2*(tilt_pivot_x-tilt_foot_w/2-tilt_axial_gap-4.5),
                     2*(abs(speaker[0])-speaker_access_r-slide-2));
// Keep 16 mm inside the drawer opening, plus the thickness of the stand's rear wall.
rear_drawer_travel=rear_drawer_depth-16;
rear_drawer_stop_y=rear_drawer_front+12;
rear_drawer_lock_x=rear_drawer_width/2-12;
// Keep the lock pocket behind the access for the hinge screws.
rear_drawer_lock_y=body_d+.5;
rear_drawer_stowed_lock_y=rear_drawer_lock_y-rear_drawer_travel;

module drawer_channels(){
 start=-W/2-stand_outer-e;
 end=W/2+stand_outer+e;
 x=(start+end)/2;
 length=end-start;
 // The two rails retain the drawer along its long edges and leave access from below.
 box(x,drawer_y,drawer_bottom-slide,length,drawer_depth+2*slide,
     -tilt_base-drawer_bottom+slide+e);
 box(x,drawer_y,-drawer_base-e,length,drawer_depth-6,drawer_bottom+drawer_base+2*e);
 box(x,drawer_lip_y,drawer_top-e,length,drawer_lip_w+2*slide,5.1);
 // The circular pin bears on either flat end of the track.
 box(0,drawer_stop_y,-tilt_base-e,2*drawer_stop_offset+drawer_stop_pin,
     drawer_stop_pin+2*slide,1.65);
}

module drawer_stop_socket(x,y){
 translate([x,y,drawer_bottom]){
  translate([0,0,-e])cylinder(d=drawer_stop_pin+2*slide,h=3.2+2*e,$fn=40);
  box(0,0,-e,3+2*slide,7+2*slide,3.2+2*e);
  translate([0,0,1.8])cylinder(d=8.1,h=1.4+e,$fn=48);
  for(s=[-1,1])translate([s*5,0,0])sphere(r=.65,$fn=24);
 }
}

module drawer_stop(){
 // The wings engage after a quarter turn. The small bumps index the grip.
 union(){
  rounded(11.8,3.2,1.4,-1.65,1.55,0,0);
  translate([0,0,-.2])cylinder(d=drawer_stop_pin,h=7.2,$fn=40);
  box(0,0,1.9,7,3,1.15);
  for(s=[-1,1])translate([s*5,0,-.32])sphere(r=.55,$fn=24);
 }
}

module side_phone_drawer(){
 assert(drawer_depth>62 && drawer_stop_offset>10,
        "FM-1 profile too small for the phone drawer");
 difference(){
  intersection(){
   rounded(W-.7,D-.7,corner+wall+fit-.35,drawer_bottom,8);
   rounded(drawer_width,drawer_depth,3,drawer_bottom,8,drawer_x,drawer_y);
   union(){
    box(drawer_x,drawer_y,drawer_bottom,drawer_width,drawer_depth,drawer_top-drawer_bottom);
    box(drawer_x,drawer_lip_y,drawer_top-e,drawer_width,drawer_lip_w,4.8+e);
   }
  }
  for(s=[-1,0,1])drawer_stop_socket(s*drawer_stop_offset,drawer_stop_y);
  // Center the opening to leave matching side webs. Give its rounded
  // corners room to clear the feet when the drawer is stowed.
  foot_clearance=tilt_axial_gap+slide;
  opening_half_w=tilt_pivot_x+max(9,tilt_foot_w/2+foot_clearance+abs(drawer_x)+1);
  opening_rear=tilt_pivot_y+3+slide;
  rounded(2*opening_half_w,opening_rear-tilt_pocket_front,2,drawer_bottom-e,
          drawer_top-drawer_bottom+2*e,drawer_x,(tilt_pocket_front+opening_rear)/2);
  // The speaker remains vented with the drawer closed.
  for(i=[-2:2],j=[-2:2])let(dx=5.3*(i+(abs(j)%2)/2),dy=4.6*j)
   if(norm([dx,dy])<speaker[2]/2-2.1)
    translate([speaker[0]+dx,speaker[1]+dy,drawer_bottom-e])
     cylinder(d=4.2,h=drawer_top-drawer_bottom+2*e);
 }
}

module rear_drawer_channels(){
 assert(rear_drawer_width>=45 && rear_drawer_travel>=15,
        "FM-1 profile too small for the rear phone drawer");
 start=rear_drawer_front-slide;
 end=body_d+wall+fit+stand_outer+e;
 box(0,(start+end)/2,drawer_bottom-slide,rear_drawer_width+2*slide,end-start,
     -tilt_base-drawer_bottom+slide+e);
 box(0,(start+end)/2,-drawer_base-e,rear_drawer_width-6,end-start,
     drawer_bottom+drawer_base+2*e);
 // The same stop pin and end clearance, along the new slide axis.
 box(0,rear_drawer_stop_y+rear_drawer_travel/2,-tilt_base-e,
     drawer_stop_pin+2*slide,rear_drawer_travel+drawer_stop_pin,1.65);
 for(y=[rear_drawer_stowed_lock_y,rear_drawer_lock_y])
  translate([rear_drawer_lock_x,y,-tilt_base-e])
   cylinder(d=drawer_stop_pin+2*slide,h=1.65,$fn=40);
 // Open the deeper skirt under the feet without cutting into the guide rails.
 foot_exit=tilt_pivot_y+7.5;
 for(s=[-1,1])
  box(s*tilt_pivot_x,(tilt_pocket_front+foot_exit)/2,-drawer_base-e,
      tilt_foot_w+2*tilt_axial_gap,foot_exit-tilt_pocket_front,drawer_base-tilt_base+2*e);
}

module phone_drawer(){
 if(drawer_rear_slide)
  difference(){
   rounded(rear_drawer_width,rear_drawer_depth,3,drawer_bottom,drawer_top-drawer_bottom,
           0,(rear_drawer_front+drawer_rear)/2);
   drawer_stop_socket(0,rear_drawer_stop_y);
   drawer_stop_socket(rear_drawer_lock_x,rear_drawer_stowed_lock_y);
   // The pull recess opens downward and at the rear edge.
   rounded(24,8,3,drawer_bottom-e,1.4+e,0,drawer_rear-1);
  }
 else side_phone_drawer();
}

module stand_rim(){
 r=corner+wall+fit;
 difference(){
  stand_outline(-1.2,stand_rim_h+1.2);
  rounded(W+2*slide,D+2*slide,r+slide,0,stand_rim_h+e);
  hull(){
   rounded(W+2*slide,D+2*slide,r+slide,stand_rim_h-.8,e);
   rounded(W+2*(slide+.8),D+2*(slide+.8),r+slide+.8,stand_rim_h,e);
  }
  if(base+port_bottom<stand_rim_h+.5)
   box(port_x,body_d+wall+fit,base+port_bottom-.5,port_w+2,2*stand_outer+2,stand_rim_h);
 }
 for(s=[-1,1],y=[body_d*.26,body_d*.74])
  hull(){
   box(s*(W/2+(slide-stand_grip+.35)/2),y,1.7,slide+stand_grip+.35,8,1);
   box(s*(W/2+slide+.15),y,1,.6,8,e);
   box(s*(W/2+slide+.15),y,3.7,.6,8,e);
  }
}

module tilt_stand(){
 depth=drawer_enabled?drawer_base:tilt_base;
 difference(){
  union(){
   stand_rim();
   tilt_base_shell();
   if(drawer_enabled)stand_outline(-drawer_base,drawer_base-tilt_base+e);
  }
  if(drawer_enabled)
   if(drawer_rear_slide)rear_drawer_channels();else drawer_channels();
  for(s=[-1,1]){
   toe_y=tilt_pivot_y-tilt_toe+5;
   // Push the folded foot from above after lifting the tray out of its collar.
   rounded(9,10,3,-2,2+e,s*tilt_pivot_x,toe_y);
   if(drawer_enabled && drawer_rear_slide)
    rounded(18,9,3,-drawer_base-e,drawer_base-tilt_base+2*e,s*tilt_pivot_x,toe_y);
  }
  // The heel of the short foot swings into the underside of the collar floor.
  if(tilt_pip && !drawer_enabled)for(s=[-1,1])
   box(s*tilt_pivot_x,tilt_pivot_y,-1.2-e,tilt_foot_w+2*tilt_axial_gap,4.6,.46+e);
  // At full deployment, the toe faces and the front bevel form one floor plane.
  front_y=-wall-fit-stand_outer-e;
  rotate([90,0,90])linear_extrude(W+2*stand_outer+2*e,center=true)
   polygon([[front_y,-depth-e],
            [front_y,-depth+(tilt_contact_y-front_y)*tan(tilt_angle)],
            [tilt_contact_y,-depth],[tilt_contact_y,-depth-e]]);
  speaker_access(-depth-e,depth+2*e);
 }
}
module tray(){
 difference(){
  union(){
   difference(){
    union(){
     footprint(0,deck);
     difference(){
      rounded(W,D,corner+wall+fit,deck-e,lid_seam-deck+e);
      rounded(W-2*lid_seat,D-2*lid_seat,corner+wall+fit-lid_seat,
              deck-2*e,lid_seam-deck+4*e);
      // Expose the lid shoulder to a fingertip without opening into the tray.
      rounded(22,5,2,lid_seam-1.25,1.25+e,0,-wall-fit);
     }
    }
    rounded(body_w+2*fit,body_d+2*fit,corner+fit,floor_h,deck);
    difference(){
     rear=body_d+fit+wall;
     port_profile(rear+e,wall+2*e);
     for(s=[-1,1])
      box(port_x+s*(port_w/2-.38),rear-wall/2-port_cover_depth/2-e,port_center,1,
          wall-port_cover_depth,port_height-2*port_radius);
    }
    for(i=[0:len(feet)-1])translate([feet[i][0],feet[i][1],base-foot_h-e])
     cylinder(d=foot_diameter(i)+2*fit,h=floor_h+1);
    if(pip){
     speaker_circle(speaker[2]+2*slide,-e,floor_h+2*e);
     translate([speaker[0],speaker[1],2.05])
      cylinder(d1=speaker[2]+2*slide,d2=speaker[2]+3.6+2*slide,h=1.8);
    }else{
     speaker_entry(-e,floor_h+2*e);
     // The uncut lower lip captures the tabs after a quarter turn.
     for(a=bayonet_angles)
      speaker_sector(a,bayonet_turn+bayonet_lug_half,bayonet_lug_r+slide,
                     bayonet_lip,floor_h-bayonet_lip+e);
    }
   }
   // Small support pads on solid lands, clear of the rubber feet and speaker.
   for(x=[-37,37],y=[13,body_d-13])box(x,y,floor_h-e,11,8,base-floor_h+e);
  }
  sockets();
  lid_detent_sites(){
   lid_tab_pocket(lid_bottom-.12,ledge-lid_bottom+.14);
   box(0,1.03,lid_bottom+.65,5.6,.5,.95);
  }
 }
}
module snap_tabs(){
 long_edge_sites()long_edge_tab();
 for(s=[-1,1],y=short_edge_clip_y){
 box(s*(W/2-(wall+.08+1.15)/2),y,deck-4.4,wall+.08-1.35,8.6,4.5);
 hull(){box(s*(W/2-1.4),y,deck-4.2,.35,5,.2);
 box(s*(W/2-1.08),y,deck-3.4,.36,6,.65);}
}}
module keyboard_rail(z,h,s){
 length=keyboard[2]-12;
 y=keyboard[1]+s*((keyboard[3]+keyboard_opening_extra-insert_rail_width)/2-insert_rail_clearance);
 hull(){
  rounded(length,1.82,.89,z,e,keyboard[0],y);
  rounded(length,insert_rail_width,insert_rail_width*.49,z+h-e,e,keyboard[0],y);
 }
}
module keyboard_pins(z,d1,d2,h){
 for(s=[-1,1],v=[-.28,.28])
  translate([keyboard[0]+s*(keyboard[2]/2+2.8),keyboard[1]+v*keyboard[3],z])
   cylinder(d1=d1,d2=d2,h=h,$fn=32);
}
module frame(){
 difference(){
  rounded(W-2*frame_inset,D-2*frame_inset,corner+wall+fit-frame_inset,deck,plate);
  lid_detent_sites()lid_tab_pocket(deck-e,plate+2*e);
  translate([screen[0],screen[1],ledge-bezel_depth])
   linear_extrude(bezel_depth+e)offset(delta=.15)bezel_outline();
  rounded(keyboard[2]+keyboard_opening_extra,keyboard[3]+keyboard_opening_extra,6.3,deck-e,plate+1,keyboard[0],keyboard[1]);
  rounded(glass[0]+.8,glass[1]+.8,5.5,deck-e,3,screen[0],screen[1]);
  for(p=knobs)translate([p[0],p[1],deck-e])cylinder(d=cap_d+2.95,h=3);
  for(b=buttons)rounded(b[2]+1,b[3]+1,b[4],deck-e,3,b[0],b[1]);
  if(keyboard_cover=="included")
   keyboard_pins(ledge-1.05,insert_pin_hole_d,insert_pin_hole_d,1.05+e);
 }
 intersection(){
  snap_tabs();
  union(){
   rounded(W,D,corner+wall+fit,deck-5,5);
   rounded(W-2*frame_inset,D-2*frame_inset,corner+wall+fit-frame_inset,
           deck-e,2*e+.1);
  }
 }
}
module keyboard_insert(){
 notch_y=keyboard[1]-insert_d/2-3;
 difference(){
  union(){
   soft_rounded(keyboard[2]+8.1,insert_d,7.5,insert_z,insert_h,keyboard[0],keyboard[1],edge_radius*.5);
   pin_d=insert_pin_hole_d-2*insert_pin_clearance;
   keyboard_pins(ledge-insert_pin,pin_d-.3,pin_d,
                 insert_z-ledge+insert_pin+.06);
   rail_h=insert_z-ledge+.73+.15;
   for(s=[-1,1])keyboard_rail(ledge-.73,rail_h,s);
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
  translate([keyboard[0],notch_y,insert_z-e])
   scale([1.9,1,1])cylinder(r1=4.65,r2=4,h=.45+e,$fn=36);
 }
}
module lid_detent_sites(){
 for(side=[-1,1],y=[22,71])
  translate([side*W/2,y,0])rotate([0,0,side*90])children();
}
module lid_tab_pocket(z,h){
 box(0,2.25,z,6.6,2.5,h);
}
module lid(){
 top=panel_top;
 r=corner+wall+fit;
 difference(){
  soft_rounded(W,D,r,lid_seam,top-lid_seam,lower=false);
  rounded(W-2*lid_wall,D-2*lid_wall,r-lid_wall,lid_seam-e,top-roof-lid_seam+e);
 }
 lid_detent_sites(){
  tab_inner=min(2.55,wall+fit-.15);
  tab_outer=1+slide;
  hull(){
   box(0,(tab_outer+tab_inner+.18)/2,lid_bottom,5.4,tab_inner-tab_outer-.18,e);
   box(0,(tab_outer+tab_inner)/2,lid_bottom+.45,5.8,tab_inner-tab_outer,e);
   box(0,(tab_outer+tab_inner)/2,lid_seam-e,5.8,tab_inner-tab_outer,2*e);
  }
  translate([0,tab_outer+.15,lid_bottom+1.1])
   scale([2.5,slide+.27,.55])sphere(r=1,$fn=24);
 }
 // Seat the rib on the narrow land between the keyboard and controls.
 key_edge=keyboard[1]+insert_d/2;
 control_edge=min(screen[1]-glass[1]/2-.4,
                  min([for(b=buttons)b[1]-b[3]/2-.5]));
 rib_w=min(1.1,control_edge-key_edge-.4);
 rib_y=(key_edge+control_edge)/2;
 if(rib_w>0)
  hull(){
   rib_span=W-2*(lid_wall-e);
   box(0,rib_y,ledge,rib_span,rib_w,e);
   box(0,rib_y,top-roof-e,rib_span,3,2*e);
  }
}
module bezel_outline(){
 difference(){
  union(){
   radius=bezel_shape=="bubble"?bezel_corner+2:bezel_corner;
   offset(r=radius)square([bw-2*radius,bh-2*radius],center=true);
   if(bezel_badge!="none")
    translate([0,-bh/2+.4])offset(r=2.5)square([18,2],center=true);
  }
  if(bezel_shape=="cloud")
   for(side=[-1,1],p=[-.245,0,.245]){
    translate([p*bw,side*(bh/2+3.4)])circle(r=4.35);
    translate([side*(bw/2+3.4),p*bh])circle(r=4.35);
   }
 }
}
module bezel(){
 translate([screen[0],screen[1],ledge])difference(){
  union(){
   translate([0,0,-bezel_depth])linear_extrude(bezel_depth)bezel_outline();
   rounded(glass[0]+.8-2*bezel_press,glass[1]+.8-2*bezel_press,5.5,
           -plate+.06,plate-bezel_depth-.04,0,0);
   for(side=[-1,1],y=[-8,8]){
    x=side*((glass[0]+.8)/2-bezel_press-.22);
    translate([x,y,-plate+.09])cylinder(r1=.19,r2=.34,h=plate-bezel_depth-.14,$fn=22);
   }
  }
  rounded(display[0]+1.4,display[1]+1.4,1.3,-plate,plate+e,0,0);
  if(bezel_badge=="engraved" && len(bezel_label)>0)
   translate([0,-bh/2+.4,-.35])linear_extrude(.35+e)
    text(bezel_label,size=3.25,font="Liberation Mono:style=Bold",halign="center",valign="center");
 }
}
function rect_gap(p,x,y,w,d)=norm([max(0,abs(p[0]-x)-w/2),max(0,abs(p[1]-y)-d/2)]);
pair_gap=min([for(i=[0:len(knobs)-2],j=[i+1:len(knobs)-1]) norm(knobs[i]-knobs[j])]);
neighbor_gap=min(concat(
 [for(p=knobs)rect_gap(p,screen[0],screen[1]-1.55,bw,bh+3.1)],
 [for(p=knobs,b=buttons)rect_gap(p,b[0],b[1],b[2],b[3])],
 [for(p=knobs)rect_gap(p,keyboard[0],keyboard[1],keyboard[2]+8.1,insert_d)],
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
// Cut two helical groove families into a shallow shell following the actual outline.
module knurl_grooves(){
 r=cap_d/2;
 depth=.32;
 h=cap_h-.8;
 twist=h*tan(knurl_angle)*180/(PI*r);
 difference(){
  intersection(){
   difference(){
    knob_blank();
    scale([1-depth/r,1-depth/r,1])knob_blank();
   }
   union()for(hand=[-1,1])
    translate([0,0,.4])linear_extrude(height=h,twist=hand*twist,slices=ceil(twist/5),convexity=12)
     polygon([for(i=[0:17],j=[0:3])
      let(a=i*20+[-2,-1.9,1.9,2][j],rad=j==1 || j==2?sweep_r+1:.1)
      [rad*cos(a),rad*sin(a)]]);
  }
  if(knob_mark=="side_tab" || knob_mark=="side_groove" || knob_mark=="side_empty")
   box(0,-sweep_r/2,0,2.1,sweep_r+1,cap_h);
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
  if(knob_pattern=="knurled")knurl_grooves();
  else if(knob_shape[0]!="m" || knob_shape[1]!="w")if(knob_pattern!="smooth")for(i=[0:teeth-1])
   if((knob_mark!="side_tab" && knob_mark!="side_groove" && knob_mark!="side_empty")
      || min(i,teeth-i)>1)
     rotate([0,0,i*360/teeth])translate([0,-radius,-e])
      rotate([0,knob_pattern=="diagonal"?knob_texture_angle:0,0])cylinder(d=teeth==36?.58:.72,h=flute_h);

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
module grille(){
 if(pip)pip_grille();
 else difference(){
  union(){
   speaker_circle(2*bayonet_flange_r,-bayonet_flange_h,bayonet_flange_h-.10);
   speaker_circle(2*(bayonet_r-slide),-.15,1.47);
   for(a=bayonet_angles)
    speaker_sector(a+bayonet_turn-bayonet_lug_half,2*bayonet_lug_half,
                   bayonet_lug_r,1.10,.87,bayonet_r-slide-.5);
  }
  translate([speaker[0],speaker[1],-bayonet_flange_h]){
   if(grille_style=="bezel")translate([0,0,-e])cylinder(d=speaker[2]-2.65,h=floor_h+1+2*e);
   else translate([0,0,-e])grille_holes();
   for(s=[-1,1])box(0,s*13.55,-e,4.5,1.45,.55+e);
  }
 }
}
module port_cover(){
 rear=body_d+fit+wall;
 thickness=port_cover_depth;
 difference(){
  union(){
   port_profile(rear,thickness,slide,edge_radius*3/7);
   // Small friction pads touch the side faces, clear of the rounded corners.
   for(s=[-1,1],dz=[-port_height*.23,port_height*.23])
    hull(){
     box(port_x+s*(port_w/2-slide-.22),rear-thickness*.68,port_center+dz,.5,.7,1.35);
     box(port_x+s*(port_w/2-.08),rear-thickness*.68,port_center+dz+.25,.3,.45,.75);
    }
  }
  translate([port_x,rear+e,port_center])rotate([90,0,0])
   hull(){
    rounded(16,4,1.8,0,e,0,0);
    rounded(16,5.4,1.8,thickness*.54,thickness*.12,0,.55);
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
if(part=="front_tray_sample")intersection(){tray();box(20,0,deck-6,18.3,10.2,12);}
else if(part=="front_frame_sample")intersection(){frame();box(20,0,deck-6,18.3,10.2,12);}
else if(part=="rear_tray_sample")intersection(){tray();box(rear_sample_x,body_d,deck-6,18.3,10.2,12);}
else if(part=="rear_frame_sample")intersection(){frame();box(rear_sample_x,body_d,deck-6,18.3,10.2,12);}
else if(part=="tray_sample")intersection(){tray();snap_sample();}
else if(part=="frame_sample")intersection(){frame();snap_sample();}
else if(part=="rail_sample")intersection(){frame();box(screen[0],screen[1],deck-1,bw+7,bh+6,8);}
else if(part=="port_sample")intersection(){tray();box(port_x,body_d,0,port_w+12,12,deck+1);}
else if(part=="corner_sample")intersection(){tray();box(-body_w/2+16,10,-1,40,26,deck+2);}
else if(part=="lid_sample")intersection(){lid();box(W/2,22,lid_bottom-e,10,9,panel_top-lid_bottom+2*e);}
else if(part=="lid_rail_sample")intersection(){tray();box(W/2,22,lid_bottom-.8,10,9,ledge-lid_bottom+1);}
else if(part=="speaker_sample")intersection(){tray();speaker_circle(speaker[2]+8,-1,floor_h+1.01);}
else if(part=="tray")tray();else if(part=="frame")frame();else if(part=="keyboard_insert")keyboard_insert();
else if(part=="transport_lid")lid();else if(part=="bezel")bezel();else if(part=="knob")knob();else if(part=="knob_marker")marker(true);else if(part=="knob_mono"){knob();marker(true);}
else if(part=="tilt_stand"){
 tilt_stand();
 if(tilt_pip)for(s=[-1,1])
  translate([s*tilt_pivot_x,tilt_pivot_y,tilt_pivot_z])tilt_foot();
}else if(part=="tilt_foot")tilt_foot();else if(part=="phone_drawer")phone_drawer();
else if(part=="drawer_stop")drawer_stop();
else if(part=="port_cover")port_cover();else if(part=="grille")grille();else if(part=="device")device();
else if(part=="port_visual")
 for(i=[0:len(port_plugs)-1])intersection(){
  port_recess(i,2);box(port_x,body_d-1.69,base,port_w+5,.1,body_h);
 }
else if(part=="screen_glass")rounded(display[0],display[1],1,base+body_h,.18,screen[0],screen[1]);
else if(part=="assembly"){color("DimGray")tray();color("SlateGray")frame();color("Wheat")bezel();color("DarkSeaGreen")grille();
 if(tilt_feet!="omitted")color("#34444b")tilt_stand();
 if(drawer_enabled){
  travel=show_drawer?(drawer_stop_position==1?-2:1-drawer_stop_position)*drawer_stop_offset:0;
  translate(drawer_rear_slide?[0,show_drawer?rear_drawer_travel:0,0]:[travel,0,0]){
   color("#4d9a8e")phone_drawer();
   color("#bb773f")translate(drawer_rear_slide?[0,rear_drawer_stop_y,drawer_bottom]:
                             [drawer_stop_position*drawer_stop_offset,drawer_stop_y,drawer_bottom])drawer_stop();
   if(drawer_rear_slide && show_drawer_lock)
    color("#bb773f")translate([rear_drawer_lock_x,rear_drawer_stowed_lock_y,drawer_bottom])drawer_stop();
  }
 }
 if(tilt_feet!="omitted")for(s=[-1,1])color("#70b7a3")
  translate([s*tilt_pivot_x,tilt_pivot_y,tilt_pivot_z])rotate([show_tilt?90:0,0,0])tilt_foot();
 for(p=knobs)translate([p[0],p[1],base+body_h]){color("Coral")knob();color("Ivory")marker(true);}
 if(show_keys && keyboard_cover=="included")color("#84aba0")keyboard_insert(); if(show_panel)color("#6e9592")lid(); if(show_ports)color("#84aba0")port_cover(); if(show_device)color("#988d78")device();}
