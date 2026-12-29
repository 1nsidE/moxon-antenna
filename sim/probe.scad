include <../moxon-frame_v3.scad>
echo(str("SIM{\"A\":",A,",\"B\":",B,",\"C\":",C,",\"D\":",D,",\"E\":",E,
 ",\"bend\":",wire_bend_radius,",\"driver_end_x\":",driver_end_x,",\"wire_z\":",wire_groove_z,
 ",\"coax_z\":",coax_z,",\"thick\":",frame_thickness,",\"feed_bottom_y\":",pocket_inner_y,
 ",\"hb_start_y\":",handle_bend_start_y,",\"hb_r\":",handle_bend_radius,",\"h_end_y\":",handle_end_y,
 ",\"h_tip_x\":",handle_tip_x,",\"sma_z\":",sma_axis_z,",\"sma_port_end_x\":",sma_port_end_x,
 ",\"cap_top_z\":",cap_top_z,",\"cap_ceiling_z\":",cap_ceiling_z,
 ",\"cap_center_y\":",(recess_inner_y + frame_outer_y)/2,
 ",\"frame_outer_y\":",frame_outer_y,",\"has_divider\":",has_divider,",\"has_sma\":",has_sma,
 ",\"has_sma_cover\":",has_sma_cover,",\"sma_cover_upright\":true,\"sma_cover_x\":",handle_tip_x + sma_depth - sma_cover_clearance,",\"sma_cover_z\":",sma_axis_z,
 ",\"collar_x\":",handle_tip_x + sma_collar_seat,",\"ferrule_x\":",handle_tip_x + sma_collar_seat + sma_ferrule_gap,
 ",\"ferrule_len\":",sma_ferrule_length,",\"ferrule_dia\":",sma_ferrule_dia,",\"neck_dia\":",sma_neck_dia,"}"));
