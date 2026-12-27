// "Self-calculating Moxon antenna frame generator"
// Original idea: https://www.thingiverse.com/thing:2068392
// Based on empirical formulas by L.B. Cebik (W4RNL)
// https://www.antenna2.net/cebik/books/Moxon-Rectangle-Notes.pdf
// 2025 DO2THX (tom@jitter.eu)
// License: CC-BY-NC-SA
//
// Coordinates used throughout this file:
//   X  across the antenna; the handle end points towards -X
//   Y  from the reflector (-Y) to the driver and feedpoint (+Y)
//   Z  from the back face (0, flat on the print bed) to the front face
//
// Antenna dimensions follow Cebik's naming:
//   A  overall width             B  driver tail
//   C  gap between the tails     D  reflector tail
//   E  overall depth (B + C + D)

/* [Antenna] */

// Design frequency (MHz)
freq_mhz = 433; // 0.01
// Antenna wire diameter (mm)
wire_dia_mm = 1.0; // 0.1
// Frequency multiplier compensating for plastic near the wire (see README); measure with 1.0 first
correction_factor = 1.1; // 0.01

/* [Wire groove] */

// Wire groove clearance for 3D printing (mm)
wire_tolerance = 0.1; // 0.01
// Front opening of the wire groove, as a fraction of its diameter
channel_opening_ratio = 0.75; // 0.01
// Groove bend radius at the corners, in wire diameters; about 1.5 is the practical minimum for solid copper
wire_bend_ratio = 1.5; // 0.1

/* [Feedpoint] */

// Spacing of the two driver halves at the feedpoint (mm); sets the recess width. With the
// divider, the driver wires run on almost up to it; without it, they end this far apart
feed_gap = 3; // 0.1
// How far the opening under the cap runs in from the driver wire along the spine (mm). The
// first 10 mm are the solder pocket; beyond it the coax lies in a groove, with the lower half
// in the frame and the upper half in the cap
feedpoint_reach = 10; // 0.1
// Divider between the two driver ends, from the frame's outer edge into the recess
feedpoint_divider = true;
// How far the divider runs past the driver wire into the recess (mm). Short keeps the
// coax shield ending right at the wire, with the shortest unshielded leads
feedpoint_divider_reach = 1; // 0.1
// Length of the slope that lifts the coax end up to the driver wire (mm); 0 leaves it out
feedpoint_ramp_length = 6; // 0.1
// Bevelled seat around the recess for a separate cap that closes it from the front and
// at the outer edge; export the cap by setting part to "feedpoint_cap"
feedpoint_cap = true;

/* [Frame] */

// Frame band width, centered on the wire (mm)
frame_width = 7.0; // 0.1
// Minimum frame thickness (mm); grows automatically to fit the wire and coax channels
minimum_frame_thickness = 2.5; // 0.1
// Roundover on the external front and back edges (mm); both faces stay flat. 0 gives square edges
edge_rounding = 0.3; // 0.01

/* [Channel stack, back to front] */

// Floor under the channels, as a fraction of the frame thickness
channel_floor_ratio = 0.1; // 0.01
// Material between the coax tunnel and the wire groove (mm)
channel_separation = 0.4; // 0.01
// Material above the wire groove (mm)
channel_cover_thickness = 0.4; // 0.01

/* [Skeleton] */

// Width of the inner and outer rails on either side of the wire (mm)
rail_width = 1.2; // 0.1
// Height of the rail strips along the back and front faces between bridges (mm)
rail_height = 1.6; // 0.1
// Length of each bridge along the wire (mm)
bridge_width = 3; // 0.1
// Maximum distance between bridges along the wire (mm)
bridge_pitch = 25; // 0.1
// Fill the frame corners solid, instead of holding each wire bend with one bridge
solid_corners = false;
// Width of the braces joining the reflector and driver halves (mm)
brace_width = 3.5; // 0.1
// Width of the solid coax spine across the middle of the antenna (mm); never narrower than the feedpoint recess
spine_width = 10.4; // 0.1

/* [Handle] */

// Handle extent along -X (mm); set to 0 to disable the handle, the coax tunnel and the connector
handle_length = 60; // 0.1
// Handle width (mm); never narrower than the feedpoint recess
handle_width = 21; // 0.1
// Straight handle section between the frame and the bend (mm)
handle_base_length = 20; // 0.1
// Radius of the 90-degree handle bend (mm)
handle_bend_radius = 15; // 0.1

/* [Coax and SMA connector] */

// Coax tunnel diameter (mm): RG316 is 2.5 mm nominal, plus printing clearance; 0 leaves the tunnel out
coax_dia = 2.6; // 0.01
// Port in the handle end for the SMA plug's static body; "none" runs the coax out of the handle end
connector = "sma"; // ["none", "sma"]
// SMA plug static body diameter, behind the nut (mm); measure your connector
sma_body_dia = 6.5; // 0.01
// Split the handle end into a cradle and a cover that clicks onto it, with a wall that drops into
// the gap between the plug's collar and its crimp ferrule; export the cover by setting part to "sma_cover"
sma_cover = true;
// How far the cover's hooks catch in the handle (mm); more holds tighter but bends the legs further
sma_cover_catch = 0.3; // 0.05
// Gap between the cover and the handle (mm); raise it if the cover is too tight
sma_cover_clearance = 0.1; // 0.01
// Length of the plug's fixed collar behind the nut (mm)
sma_collar_length = 1.3; // 0.1
// Gap left between the collar and the ferrule when crimping (mm); the wall fills it
sma_ferrule_gap = 1.3; // 0.1
// Diameter of the cable in that gap: the braid over the crimp post (mm)
sma_neck_dia = 3.2; // 0.1
// Largest diameter of the ferrule after crimping (mm)
sma_ferrule_dia = 3.8; // 0.1
// Length of the ferrule (mm)
sma_ferrule_length = 9; // 0.1
// Depth of the plain round port used without the cover (mm); it can be shorter than the static body, which then sticks out
sma_port_depth = 8; // 0.1
// Wall around the SMA port (mm)
sma_wall = 1.2; // 0.1

/* [Rendering] */

// Part to render: the frame, the feedpoint cap or the SMA cover lying ready to print, or all assembled as a preview
part = "frame"; // ["frame", "feedpoint_cap", "sma_cover", "assembly"]
// Most segments in a circle; small curves use fewer, as many as they need to look round
$fn = 64;

/* [Hidden] */

// ===== FIXED DESIGN CONSTANTS =====

// Frame outline
outline_convex_fillet = 3;    // Rounding of the outer corners of the frame and handle
outline_concave_fillet = 1.5; // Rounding where the frame, spine, handle and braces meet
tail_gap_radius = 1;          // Rounding of the tail ends at the gap

// Skeleton
frame_corner_radius = 3;      // Rounding of the frame cutouts around the wire bends
cutout_radius = 0.6;          // Rounding of the skeleton windows and rail openings
min_rail_opening = 2;         // Shorter rail openings are left out and the rail stays solid
bridge_corner_margin = 1;     // How far before each bend the inner rail's openings stop
bridge_arch_min_cover = 0.6;  // Thinnest plastic between a bridge arch and the wire groove
bridge_arch_min_height = 0.5; // Lower arches are left out and the bridges stay solid
handle_fillet_clearance = 2;  // Solid rail kept beside the handle root for its fillets

// Feedpoint recess: the solder pocket at the driver wire, then the coax groove
recess_solder_length = 2.5;   // Driver wire end exposed in the recess on each side of the feed gap
recess_side_wall = 1.2;       // Solid plastic beside the recess, sets the narrowest spine and handle
recess_corner_radius = 1.5;   // Rounding of the inner end of the recess
recess_mouth_radius = 1;      // Rounding where the recess opens through the top edge
pocket_max_length = 10;       // Longest solder pocket; the rest of feedpoint_reach becomes the coax groove
pocket_flat_floor = 3;        // Flat floor kept at the pocket's inner end, where the coax enters it
coax_groove_min_length = 2;   // A shorter groove is left out and the pocket takes its length

// Feedpoint divider and ramp
divider_width = 1;            // Thickness of the divider between the two driver wire ends
divider_wire_clearance = 0.1; // Space left between each driver wire end and the divider
ramp_steps = 16;              // Sections along the ramp's S-curve

// Feedpoint cap
cap_bevel_depth = 0.6;        // Depth of the 45-degree seat in the frame and of the matching cap edge
cap_solder_room = 1;          // Free height kept above the driver wire for the solder joints
cap_skin = 0.6;               // Solid top of the cap, above the hollow for the joints and the coax end
cap_rim_wall = 0.6;           // Width of the bevelled rim at its lower edge
cap_clearance = 0.1;          // Gap between the cap and the frame, on every side
cap_top_chamfer = 0.3;        // Chamfer around the top of the cap
cap_plug_setback = 0.6;       // Space left between the driver wire and the cap's plugs in the recess mouth
cap_min_plug_length = 1;      // Shorter mouth plugs are left out

// Wire and coax
min_groove_wall = 0.8;        // Thinnest plastic that still holds the wire where the groove bends
coax_min_bend_ratio = 5;      // Tightest coax bend, as a multiple of its diameter
max_feed_gap_wl = 0.01;       // Widest spacing of the driver ends that barely shifts the resonance

// Braces
brace_end_ratio = 1.4;        // Width of the brace ends, as a multiple of brace_width
brace_flare_length = 6;       // Length of the widening at each end of a brace
brace_min_half_gap = 0.1;     // Narrower braces are left solid, with no windows

// SMA port
sma_min_cable_cover = 0.8;    // Thinnest printable plastic over the cable
sma_handle_straight = 5;      // Length of plain handle at the start of the blend
sma_min_blend_length = 30;    // Shortest blend into the port, reaching around the bend if needed
sma_run_steps = 60;           // Cross-sections along the blend and the groove behind the port

// SMA cover
sma_collar_overhang = 0.5;    // Part of the collar left outside the handle, so that the nut turns freely
sma_gap_clearance = 0.2;      // Play of the wall in the gap between the collar and the ferrule
sma_fit_clearance = 0.2;      // Added to the diameters of the neck and the ferrule
sma_ferrule_end_room = 0.5;   // Free length behind the ferrule
sma_split_rise = 1.2;         // How far the cradle's walls rise above the plug's axis; longer legs bend more easily
sma_leg_thickness = 1;        // Thickness of the cover's springy legs
sma_leg_bottom_z = 1.5;       // Height above the bed where the legs end
sma_core_wall = 0.8;          // Thinnest wall between the ferrule and a leg
sma_hook_entry = 0.5;         // Height of the hook's slope that spreads the legs when the cover goes on
sma_hook_hold = 0.25;         // Height of the hook's steeper slope that holds the cover
sma_pry_length = 4;           // Notch under each leg for lifting the cover off
sma_pry_height = 0.7;

// Curves
arc_tolerance = 0.005;        // Curves may stray this far from a true arc (mm), far below what a printer resolves
max_arc_segments = $fn;       // Segments of the largest circles; smaller ones need fewer, see arc_segments()

// ===== INPUT CHECKS =====

// Values that would break the calculation or the geometry stop the render here.
// Values that only spoil the result are reported as warnings by report_dimensions().
assert(freq_mhz > 0, "freq_mhz must be above 0");
assert(wire_dia_mm > 0, "wire_dia_mm must be above 0");
assert(correction_factor > 0, "correction_factor must be above 0");
assert(wire_tolerance >= 0, "wire_tolerance must not be negative");
assert(channel_opening_ratio > 0 && channel_opening_ratio <= 1, "channel_opening_ratio must be above 0 and at most 1");
assert(wire_bend_ratio >= 0, "wire_bend_ratio must not be negative");
assert(feed_gap >= 0, "feed_gap must not be negative");
assert(feedpoint_reach > 0, "feedpoint_reach must be above 0");
assert(feedpoint_ramp_length >= 0, "feedpoint_ramp_length must not be negative");
assert(frame_width > 0, "frame_width must be above 0");
assert(minimum_frame_thickness > 0, "minimum_frame_thickness must be above 0");
assert(edge_rounding >= 0, "edge_rounding must not be negative");
assert(channel_floor_ratio >= 0 && channel_floor_ratio < 1, "channel_floor_ratio must be at least 0 and below 1");
assert(channel_separation >= 0, "channel_separation must not be negative");
assert(channel_cover_thickness >= 0, "channel_cover_thickness must not be negative");
assert(rail_width > 0, "rail_width must be above 0");
assert(rail_height >= 0, "rail_height must not be negative");
assert(bridge_width > 0, "bridge_width must be above 0");
assert(bridge_pitch > 0, "bridge_pitch must be above 0");
assert(brace_width > 0, "brace_width must be above 0");
assert(spine_width > 0, "spine_width must be above 0");
assert(handle_length >= 0, "handle_length must not be negative");
assert(handle_width > 0, "handle_width must be above 0");
assert(handle_base_length >= 0, "handle_base_length must not be negative");
assert(handle_bend_radius > 0, "handle_bend_radius must be above 0");
assert(coax_dia >= 0, "coax_dia must not be negative");
assert(connector == "none" || connector == "sma", "connector must be \"none\" or \"sma\"");
assert(sma_body_dia > 0, "sma_body_dia must be above 0");
assert(sma_port_depth > 0, "sma_port_depth must be above 0");
assert(sma_wall > 0, "sma_wall must be above 0");
assert(sma_collar_length > sma_collar_overhang, str("sma_collar_length must be above ", sma_collar_overhang));
assert(sma_ferrule_gap > sma_gap_clearance, str("sma_ferrule_gap must be above ", sma_gap_clearance));
assert(sma_neck_dia > 0 && sma_neck_dia < sma_ferrule_dia, "sma_neck_dia must be above 0 and below sma_ferrule_dia");
assert(sma_ferrule_dia < sma_body_dia, "sma_ferrule_dia must be below sma_body_dia");
assert(sma_ferrule_length > 0, "sma_ferrule_length must be above 0");
assert(sma_cover_catch >= 0, "sma_cover_catch must not be negative");
assert(sma_cover_clearance >= 0, "sma_cover_clearance must not be negative");
assert($fn >= 8, "$fn must be at least 8");
assert(part == "frame" || part == "feedpoint_cap" || part == "sma_cover" || part == "assembly",
	"part must be \"frame\", \"feedpoint_cap\", \"sma_cover\" or \"assembly\"");

// ===== ENABLED FEATURES =====

handle_enabled = handle_length > 0;
coax_enabled = handle_enabled && coax_dia > 0;
has_sma = handle_enabled && connector == "sma";

// ===== ANTENNA DIMENSIONS =====

// The correction factor scales the design frequency, so every dimension and the
// wavelength below refer to the corrected frequency.
calculation_freq_mhz = freq_mhz * correction_factor;
wavelength = 299792.458 / calculation_freq_mhz;
wire_dia_wl = wire_dia_mm / wavelength;
diameter_valid = wire_dia_wl >= 1e-5 && wire_dia_wl <= 1e-2; // Range covered by Cebik's formulas

dimensions = moxon_dimensions_wl(log(wire_dia_wl)) * wavelength;
A = dimensions[0];
B = dimensions[1];
C = dimensions[2];
D = dimensions[3];
E = dimensions[4];

// The gap between the driver and reflector tails, on both sides of the frame
driver_tail_end_y = E/2 - B;
reflector_tail_end_y = driver_tail_end_y - C;

// ===== FRAME BAND AND CHANNEL STACK =====

// Outer edge of the frame band along Y
frame_outer_y = E/2 + frame_width/2;

// The channel stack from the back face: floor, coax, separation, wire, cover. The frame grows
// with the wire and coax diameters.
coax_layer_height = coax_enabled ? coax_dia + channel_separation : 0;
wire_groove_dia = wire_dia_mm + wire_tolerance;
frame_thickness = max(minimum_frame_thickness,
	(coax_layer_height + wire_groove_dia + channel_cover_thickness) / (1 - channel_floor_ratio));
channel_floor_thickness = frame_thickness * channel_floor_ratio;
coax_z = channel_floor_thickness + coax_dia/2;
wire_groove_bottom_z = channel_floor_thickness + coax_layer_height;
wire_groove_z = wire_groove_bottom_z + wire_groove_dia/2;

// ===== FEEDPOINT =====

// The recess leaves room to solder each driver end beside the feed gap. The spine
// and handle are never narrower than the recess and its side walls.
recess_width = feed_gap + recess_solder_length*2;
min_spine_width = recess_width + recess_side_wall*2;
handle_body_width = max(handle_width, min_spine_width);

// Inner end of the recess; it stops short of the reflector band
recess_reach_limit = E - frame_width/2 - recess_corner_radius;
recess_inner_y = E/2 - min(feedpoint_reach, recess_reach_limit);

// The recess is a solder pocket at the driver wire, open down to the coax tunnel's floor.
// In a longer recess the rest is only open down to the coax axis: the frame keeps the
// lower half of the tunnel as a groove, and a block under the cap carries the upper half.
coax_groove_length = max(0, E/2 - pocket_max_length - recess_inner_y);
has_coax_groove = coax_enabled && coax_groove_length >= coax_groove_min_length;
pocket_inner_y = recess_inner_y + (has_coax_groove ? coax_groove_length : 0);

// The divider and the ramp are measured inwards from the inner edge of the driver
// wire groove. Neither reaches the flat floor kept where the coax enters the pocket.
wire_inner_edge_y = E/2 - wire_groove_dia/2;
pocket_free_length = wire_inner_edge_y - (pocket_inner_y + pocket_flat_floor);

// The divider runs from the outer edge, so it never sticks out past it. It always
// reaches the driver wire to keep the two ends apart, even in a recess too short for
// the flat floor. It needs a feed gap wide enough for itself and the wire clearances.
divider_reach = max(0, min(feedpoint_divider_reach, pocket_free_length));
divider_start_y = wire_inner_edge_y - divider_reach;
divider_length = frame_outer_y - divider_start_y;
divider_min_feed_gap = divider_width + divider_wire_clearance*2;
has_divider = feedpoint_divider && feed_gap >= divider_min_feed_gap;

// A ramp across the recess lifts the coax end from the floor to the bottom of the
// wire groove, so the stripped leads meet the driver wires level. It rises along an
// S-curve that ends at the groove and runs flat from there to the outer edge. With no
// coax tunnel the floor is already at wire level.
ramp_length = max(0, min(feedpoint_ramp_length, pocket_free_length));
ramp_height = wire_groove_bottom_z - channel_floor_thickness;
has_ramp = ramp_length > 0 && ramp_height > 0;

// ===== FEEDPOINT CAP =====

// The cap's edge and its seat in the frame share one 45-degree bevel. The bevel leaves
// at least half of the wall beside the recess standing.
cap_bevel = min(cap_bevel_depth, recess_side_wall/2);

// On a 45-degree bevel the sideways play lets the cap sit lower by the same amount, so
// everything under the cap gets that drop on top of the clearance.
cap_vertical_clearance = cap_clearance*2;

// The floor of the recess mouth, which the ramp raises to the bottom of the wire groove.
// The coax end lies on it, with its jacket reaching almost to the driver wire.
mouth_floor_z = channel_floor_thickness + (has_ramp ? ramp_height : 0);
wire_groove_top_z = wire_groove_z + wire_groove_dia/2;
coax_end_top = coax_enabled ? mouth_floor_z + coax_dia : 0;

// The hollow under the cap clears the solder joints on the wire and the coax end,
// whichever is higher. That sets how far the cap stands above the front face.
cap_ceiling_z = max(frame_thickness,
	max(wire_groove_top_z + cap_solder_room, coax_end_top) + cap_vertical_clearance);
cap_top_z = cap_ceiling_z + cap_skin;
cap_height = cap_top_z - frame_thickness;
cap_wire_headroom = cap_ceiling_z - cap_clearance - wire_groove_top_z; // With the cap sitting at its lowest

// Two plugs under the cap close the recess mouth on either side of the divider.
cap_plug_start_y = E/2 + wire_groove_dia/2 + cap_plug_setback;
has_cap_plugs = frame_outer_y - cap_plug_start_y >= cap_min_plug_length;

// ===== WIRE LENGTHS =====

// The bend must stay larger than the groove's own half width.
wire_bend_radius = max(wire_dia_mm * wire_bend_ratio, wire_groove_dia/2 + 0.1);

// Each driver half ends next to the divider, or feed_gap/2 from the center without one.
driver_end_x = has_divider ? divider_width/2 + divider_wire_clearance : feed_gap/2;
driver_end_gap = driver_end_x * 2;

// Lengths along the groove centerline. Each bend shortens the path compared with
// a square corner.
bend_shortening = (2 - PI/2) * wire_bend_radius;
shortest_tail = min(B, D);
driver_half_wire_length = A/2 + B - bend_shortening - driver_end_x;
driver_wire_length = driver_half_wire_length * 2;
reflector_wire_length = A + 2*D - bend_shortening*2;

// Plastic left between the groove and the inner corner of the frame band, where the
// bend pulls the groove in from the square corner
corner_groove_wall = frame_width/2 * sqrt(2) - (sqrt(2) - 1) * wire_bend_radius - wire_groove_dia/2;

// ===== HANDLE =====

handle_bend_start_y = -frame_outer_y - (handle_enabled ? handle_base_length : 0);
handle_bend_center = [-handle_bend_radius, handle_bend_start_y];
handle_end_y = handle_bend_start_y - handle_bend_radius;
handle_tip_x = -max(handle_length, handle_bend_radius); // The bend alone already reaches this far

// Angle around the handle bend covered by this length along its centerline
function handle_bend_angle(arc_length) = arc_length * 180 / (PI * handle_bend_radius);

// ===== SMA PORT =====

// The plug's static body slides in along X from the handle end. Its axis sits as
// low as the wall under the port and the flat back face allow.
sma_axis_z = max(coax_enabled ? coax_z : 0, sma_body_dia/2 + sma_wall);
sma_head_height = max(frame_thickness, sma_axis_z + sma_body_dia/2 + sma_wall);
// The cover's legs need room beside the ferrule.
sma_ferrule_pocket_dia = sma_ferrule_dia + sma_fit_clearance;
sma_head_width = max(sma_body_dia + sma_wall*2, !sma_cover ? 0 :
	sma_ferrule_pocket_dia + (sma_core_wall + sma_cover_clearance + sma_leg_thickness)*2);

// With the cover, the plug lies in a cradle that is open to the front. From the handle end:
// the collar, the wall in the gap behind it, and the ferrule. Positions are measured inwards
// from the handle end. The cradle needs the straight part of the handle; when that is too
// short, the end keeps the plain round port.
sma_collar_seat = sma_collar_length - sma_collar_overhang;
sma_wall_end = sma_collar_seat + sma_ferrule_gap - sma_gap_clearance;
sma_cradle_depth = sma_collar_seat + sma_ferrule_gap + sma_ferrule_length + sma_ferrule_end_room;
has_sma_cover = has_sma && sma_cover && sma_cradle_depth <= -handle_bend_radius - handle_tip_x;

sma_depth = has_sma_cover ? sma_cradle_depth : sma_port_depth;
sma_port_end_x = min(handle_tip_x + sma_depth, -handle_bend_radius); // Stays out of the bend
sma_port_end_dia = has_sma_cover ? sma_ferrule_pocket_dia : sma_body_dia;

// The cover's legs run down both sides of the cradle's core beside the ferrule, flush with the
// handle, and hook into a groove near their lower end
sma_split_z = sma_axis_z + sma_split_rise;
sma_core_half_width = sma_head_width/2 - sma_leg_thickness - sma_cover_clearance;
sma_hook_depth = sma_cover_catch + sma_cover_clearance;

// The port sits higher than the coax tunnel. The cable climbs to it in two equal
// arcs that are level at both ends, which gives the largest bend radius that fits.
// The climb uses the straight part of the handle; when that is too short, it starts
// back inside the handle bend.
sma_straight_run = -handle_bend_radius - sma_port_end_x;
sma_cable_run = max(1, sma_straight_run,
	min(sma_min_blend_length, sma_straight_run + handle_bend_radius * PI/2));
sma_run_on_bend = has_sma ? sma_cable_run - sma_straight_run : 0;
sma_bend_start_angle = handle_bend_angle(sma_run_on_bend);
sma_cable_rise = coax_enabled ? sma_axis_z - coax_z : 0;
sma_cable_bend_radius = sma_cable_rise > 0
	? (sma_cable_run*sma_cable_run + sma_cable_rise*sma_cable_rise) / (4 * sma_cable_rise)
	: 0;

// Distances along the run where the groove and the blended end are sampled
sma_run_positions = [for (i = [0 : sma_run_steps]) i * sma_cable_run / sma_run_steps];

// Height the cable has climbed over the first arc, s along the run from the arc's level end
function sma_cable_arc_rise(s) =
	sma_cable_bend_radius - sqrt(sma_cable_bend_radius*sma_cable_bend_radius - s*s);

function sma_cable_z(s) =
	sma_cable_rise <= 0 ? coax_z :
	s <= sma_cable_run/2 ? coax_z + sma_cable_arc_rise(s) :
	sma_axis_z - sma_cable_arc_rise(sma_cable_run - s);

// The groove starts at the coax diameter at the handle bend and widens smoothly
// all the way to the port, which it meets at the port's own diameter.
function sma_groove_dia(s) =
	coax_dia + (sma_port_end_dia - coax_dia) * smoothstep(s / sma_cable_run);

// Point on the handle centerline at s along the run, as [X, Y, angle around the bend]
function sma_run_point(s) =
	let(before_straight = sma_run_on_bend - s, a = handle_bend_angle(before_straight))
	before_straight > 0
		? [handle_bend_center.x + handle_bend_radius * sin(a),
		   handle_bend_center.y - handle_bend_radius * cos(a), a]
		: [handle_bend_center.x + before_straight, handle_end_y, 0];

// Groove centerline and diameter as [X, Y, Z, diameter], from its start to the port
sma_cable_path = [for (s = sma_run_positions)
	let(point = sma_run_point(s))
	[point[0], point[1], sma_cable_z(s), sma_groove_dia(s)]];

// Along the run the handle blends into an arch around the port: 0 is the plain
// handle and 1 the finished arch.
sma_blend_start = min(sma_handle_straight, sma_cable_run/2);

// Where the flat handle outline stops; the blended end takes over from there
sma_outline_end_angle = handle_bend_angle(max(0, sma_run_on_bend - sma_blend_start));

function sma_blend(s) =
	smoothstep(max(0, min(1, (s - sma_blend_start) / (sma_cable_run - sma_blend_start))));
function sma_head_width_at(b) = handle_body_width + (sma_head_width - handle_body_width) * b;
function sma_head_height_at(b) = frame_thickness + (sma_head_height - frame_thickness) * b;

// Cross-sections of the blended end as [X, Y, angle, blend, inset], up to the tip.
// The inset rounds the outer edge of the tip.
sma_head_stations = concat(
	[for (s = sma_run_positions) concat(sma_run_point(s), [sma_blend(s), 0])],
	[for (a = [0 : 30 : 90])
		[handle_tip_x + edge_rounding * (1 - sin(a)), handle_end_y, 0, 1, edge_rounding * (1 - cos(a))]]
);

// Thinnest plastic left above and beside the groove
sma_cable_cover = min([for (s = sma_run_positions)
	let(dia = sma_groove_dia(s), b = sma_blend(s))
	min(sma_head_height_at(b) - sma_cable_z(s) - dia/2, (sma_head_width_at(b) - dia) / 2)]);

// ===== SKELETON LAYOUT =====

cross_span = frame_width + 2; // Bridges and cutters overshoot the frame band
skeleton_half_gap = frame_width/2 - rail_width;
spine_half_width = max(min_spine_width,
	handle_enabled ? min(spine_width, handle_body_width) : spine_width) / 2;
handle_root_half_width = handle_enabled ? handle_body_width/2 : spine_half_width;
rail_opening_height = frame_thickness - rail_height*2;

// Rounding of the outline's outer corners. fillet_o() erases any band narrower than
// twice its radius, and the spine is never wider than the handle.
outline_convex_radius = min(outline_convex_fillet, min(frame_width, spine_half_width*2)/2 * 0.9);

// The straight runs end where the frame corners begin. The inner rail stays full
// height around each corner, from a little before the bend.
bridge_end_x = A/2 - frame_corner_radius;
bridge_end_y = E/2 - frame_corner_radius;
corner_start_x = bridge_end_x - bridge_corner_margin;
corner_start_y = bridge_end_y - bridge_corner_margin;

// The arches under the bridges run as far as the bridges do: up to the bend, or up
// to the solid corner.
arch_end_x = solid_corners ? corner_start_x : bridge_end_x;
arch_end_y = solid_corners ? corner_start_y : bridge_end_y;

// Each corner carries one bridge across the middle of the bend, unless it is solid.
// The outer rail then stays open up to the rounded tip of the corner, which is solid.
// The bridges along a run are spaced as if that tip were one more bridge, so the
// openings in the outer rail all come out the same length. The inner rail's last
// opening is shorter: it ends where the bend begins.
corner_pillar_x = A/2 + frame_width/2 - outline_convex_radius;
corner_pillar_y = E/2 + frame_width/2 - outline_convex_radius;
run_end_x = solid_corners ? bridge_end_x : corner_pillar_x + bridge_width/2;
run_end_y = solid_corners ? bridge_end_y : corner_pillar_y + bridge_width/2;

// One straight brace on each side of the spine joins the reflector and driver halves,
// meeting each of them on a bridge centered under it. On frames too small to fit
// them beside the handle root, the handle root and spine already hold the halves
// together, and the braces are left out. Positions along a brace start at the
// reflector's inner edge.
brace_x = (spine_half_width + A/2 - frame_width/2) / 2;
brace_length = E - frame_width;
brace_end_width = brace_width * brace_end_ratio;
brace_half_gap = brace_width/2 - rail_width;
brace_flare = min(brace_flare_length, brace_length/2); // Short braces: the flares meet, never cross
brace_bridges = span_positions(bridge_width/2, brace_length - bridge_width/2, bridge_pitch);
has_braces = brace_x - brace_end_width/2 > handle_root_half_width + outline_concave_fillet
	&& brace_x + brace_end_width/2 < bridge_end_x;
has_brace_windows = has_braces && brace_half_gap > brace_min_half_gap;

// Bridge centers along each run, in ascending order. An anchor bridge holds each
// driver wire beside the feedpoint, unless the bridge under the brace sits right next to it.
// The tail tips carry no bridge, so each tail gets one bridge along its length.
driver_anchor_x = spine_half_width + bridge_width/2;
has_driver_anchor = !has_braces || brace_x - driver_anchor_x >= bridge_width * 2;

driver_bridge_x = concat(has_driver_anchor ? [driver_anchor_x] : [],
	before_corner(bridges_through_brace(driver_anchor_x), bridge_end_x));
reflector_bridge_x = before_corner(bridges_through_brace(handle_root_half_width), bridge_end_x);
driver_tail_bridge_y = before_corner(tail_bridge_positions(driver_tail_end_y, run_end_y), bridge_end_y);
reflector_tail_bridge_y = -before_corner(-tail_bridge_positions(-run_end_y, reflector_tail_end_y), bridge_end_y);

// Only the bridges that lie wholly before the bend, which starts at limit. The bend
// has its own bridge.
function before_corner(centers, limit) =
	[for (c = centers) if (solid_corners || c + bridge_width/2 <= limit) c];

// Bridges from start to run_end_x, with one centered on the brace
function bridges_through_brace(start) = has_braces
	? concat(
		span_positions(start, brace_x, bridge_pitch),
		[brace_x],
		span_positions(brace_x, run_end_x, bridge_pitch))
	: span_positions(start, run_end_x, bridge_pitch);

// Bridge centers along a tail: at least one, even on a tail shorter than the pitch
function tail_bridge_positions(start, end) =
	span_positions(start, end, min(bridge_pitch, (end - start) / 2));

// The [start, end] stretches of a run left open by bridges at the ascending centers,
// leaving out any shorter than min_length. Bridges outside the run do not extend it.
function open_spans(centers, start, end, min_length = 0.01) =
	let(edges = concat([start],
		[for (c = centers) each [for (edge = [c - bridge_width/2, c + bridge_width/2])
			max(start, min(end, edge))]], [end]))
	[for (i = [0 : 2 : len(edges) - 2]) if (edges[i + 1] - edges[i] > min_length) [edges[i], edges[i + 1]]];

// The straight runs of wire on the +X half of the frame, one per line:
// [origin, angle, bridge centers, [start, end] of the rail openings, [start, end] of the arches,
//  [start, end] of the openings in the outer rail alone]
// Along a run, the openings stop short of the handle fillets and of the free tail tips,
// which stay full height for one bridge width.
wire_runs = [
	[[0, E/2], 0, driver_bridge_x,
		[spine_half_width, corner_start_x],
		[spine_half_width, arch_end_x],
		[spine_half_width, corner_pillar_x]],
	[[0, -E/2], 0, reflector_bridge_x,
		[handle_root_half_width + handle_fillet_clearance, corner_start_x],
		[handle_root_half_width, arch_end_x],
		[handle_root_half_width + handle_fillet_clearance, corner_pillar_x]],
	[[A/2, 0], 90, driver_tail_bridge_y,
		[driver_tail_end_y + bridge_width, corner_start_y],
		[driver_tail_end_y, arch_end_y],
		[driver_tail_end_y + bridge_width, corner_pillar_y]],
	[[A/2, 0], 90, reflector_tail_bridge_y,
		[-corner_start_y, reflector_tail_end_y - bridge_width],
		[-arch_end_y, reflector_tail_end_y],
		[-corner_pillar_y, reflector_tail_end_y - bridge_width]],
];

// The arches under the bridges rise to mid-height at most and stay clear of the wire groove.
bridge_arch_height = min(frame_thickness/2, wire_groove_bottom_z - bridge_arch_min_cover);
has_bridge_arches = bridge_arch_height > bridge_arch_min_height;

// ===== OUTPUT =====

report_dimensions();

if (part == "feedpoint_cap")
	feedpoint_cap_printable();
else if (part == "sma_cover")
	sma_cover_printable();
else {
	moxon_frame();
	if (part == "assembly")
		color("orange") {
			feedpoint_cap();
			if (has_sma_cover)
				sma_cover();
		}
}

// The solid body with every channel and opening cut out of it
module moxon_frame() {
	difference() {
		union() {
			frame_body();
			if (has_sma)
				sma_head();
		}

		wire_groove();
		feedpoint_recess();
		if (feedpoint_cap)
			feedpoint_cap_seat();
		skeleton_windows();
		skeleton_rail_openings();
		bridge_arches();

		if (coax_enabled)
			coax_tunnel();

		if (has_sma_cover) {
			sma_cradle(open = true);
			sma_cover_region(0);
			sma_hooks();
			sma_pry_notches();
		} else if (has_sma)
			sma_port();
	}


	if (has_ramp)
		feedpoint_ramp();

	if (has_divider)
		feedpoint_divider();
}

// ===== ANTENNA CALCULATION =====

function quadratic(k, x) = k[0]*x*x + k[1]*x + k[2];

// Cebik's empirical 50-ohm Moxon equations. Takes the base-10 logarithm of the
// wire diameter in wavelengths (OpenSCAD's log() is base 10) and returns
// [A, B, C, D, E] in wavelengths.
function moxon_dimensions_wl(log_dia) =
	let(
		a = quadratic([-0.0008571428571, -0.009571428571, 0.3398571429], log_dia),
		b = quadratic([-0.002142857143, -0.02035714286, 0.008285714286], log_dia),
		c = quadratic([0.001809523381, 0.01780952381, 0.05164285714], log_dia),
		d = quadratic([0, 0.001, 0.07178571429], log_dia)
	)
	[a, b, c, d, b + c + d];

// ===== FRAME AND HANDLE BODY =====

// The flat frame and handle, with rounded edges and the tail gaps cut. The
// braces join after the convex fillet, which would erase bands this thin.
module frame_body() {
	rounded_extrude(frame_thickness)
		difference() {
			fillet_i(outline_concave_fillet) {
				fillet_o(outline_convex_radius) fillet_i(outline_concave_fillet)
					frame_outline_2d();
				braces_outline_2d();
			}
			tail_gaps_2d();
			if (has_sma)
				sma_replaced_handle_2d();
		}
}

// The part of the flat handle that sma_head() replaces. It is cut after the outline
// is rounded, so the cut leaves no rounded corners outside the blended end.
module sma_replaced_handle_2d() {
	margin = 1;
	cut_end_x = handle_bend_center.x - max(0, sma_blend_start - sma_run_on_bend);
	reach = 2 * (handle_bend_radius + handle_body_width);

	translate([handle_tip_x - margin, handle_end_y - handle_body_width/2 - margin])
		square([cut_end_x + 0.01 - handle_tip_x + margin, handle_body_width + margin*2]);

	if (sma_outline_end_angle > 0)
		translate(handle_bend_center)
			polygon([[0, 0], [0, -reach],
			         [reach * sin(sma_outline_end_angle), -reach * cos(sma_outline_end_angle)]]);
}

// Frame band, central spine and bent handle, before any rounding
module frame_outline_2d() {
	difference() {
		square([A + frame_width, E + frame_width], center=true);
		square([A - frame_width, E - frame_width], center=true);
	}

	// The spine remains even when the handle is disabled, and then ends flush with the
	// reflector. With a handle, both run 0.1 mm into the bend so that the parts fuse.
	handle_bottom = handle_enabled ? handle_bend_start_y - 0.1 : -frame_outer_y;
	translate([-spine_half_width, handle_bottom])
		square([spine_half_width*2, frame_outer_y - handle_bottom]);

	if (handle_enabled) {
		// Full-width handle, starting at the reflector
		translate([-handle_body_width/2, handle_bottom])
			square([handle_body_width, -E/2 - handle_bottom]);

		// Quarter-annulus forming the 90-degree bend
		outer_radius = handle_bend_radius + handle_body_width/2;
		inner_radius = max(0.01, handle_bend_radius - handle_body_width/2);
		translate(handle_bend_center)
			intersection() {
				difference() {
					circle(r=outer_radius, $fn=arc_segments(outer_radius));
					circle(r=inner_radius, $fn=arc_segments(inner_radius));
				}
				translate([0, -outer_radius])
					square(outer_radius);
			}

		// Straight end; overlaps the bend by 0.2 mm so that the two fuse
		translate([handle_tip_x, handle_end_y - handle_body_width/2])
			square([-handle_bend_radius + 0.2 - handle_tip_x, handle_body_width]);
	}
}

// Separates the driver and reflector tails completely. The strips beyond the
// frame band let fillet_i() round the corners of the tail ends.
module tail_gaps_2d() {
	outside = 2;

	mirror_x()
		translate([A/2, reflector_tail_end_y])
			fillet_i(tail_gap_radius) {
				translate([-frame_width/2, 0])
					square([frame_width, C]);
				for (edge = [-frame_width/2 - outside, frame_width/2])
					translate([edge, -outside])
						square([outside, C + outside*2]);
			}
}

// ===== WIRE GROOVE AND COAX TUNNEL =====

// Round groove with a narrower opening towards the front, so the wire snaps in
module wire_groove() {
	slot_width = wire_groove_dia * channel_opening_ratio;
	slot_height = frame_thickness - wire_groove_z + 1;

	wire_path_sweep() {
		circle(d=wire_groove_dia, $fn=arc_segments(wire_groove_dia/2));
		translate([-slot_width/2, 0])
			square([slot_width, slot_height]);
	}
}

// Sweeps a 2D profile around the wire rectangle, with tight bends at the corners.
// Profile X points across the path and profile Y towards the front face.
module wire_path_sweep() {
	x_run = A - wire_bend_radius*2;
	y_run = E - wire_bend_radius*2;

	translate([0, 0, wire_groove_z]) {
		for (x = [-A/2, A/2])
			translate([x, y_run/2, 0])
				rotate([90, 0, 0])
					linear_extrude(y_run)
						children();

		for (y = [-E/2, E/2])
			translate([-x_run/2, y, 0])
				rotate([90, 0, 90])
					linear_extrude(x_run)
						children();

		// [x sign, y sign, start angle]
		for (corner = [[1, 1, 0], [-1, 1, 90], [-1, -1, 180], [1, -1, 270]])
			translate([corner.x * x_run/2, corner.y * y_run/2, 0])
				rotate(corner.z)
					rotate_extrude(angle=90, $fn=arc_segments(wire_bend_radius + wire_groove_dia/2))
						translate([wire_bend_radius, 0])
							children();
	}
}

// Enclosed tunnel from the solder pocket, under the reflector groove and around the
// handle bend, then up to the SMA port. Only the feedpoint recess opens to the front
// face; its coax groove is the lower half of this same tunnel. With no SMA port, the
// tunnel runs level out through the end of the handle.
module coax_tunnel() {
	start_y = pocket_inner_y + recess_corner_radius; // Inside the pocket, past its rounded end
	path = has_sma ? sma_cable_path
		: [[handle_bend_center.x, handle_end_y, coax_z, coax_dia],
		   [handle_tip_x - 1, handle_end_y, coax_z, coax_dia]];
	level_bend_angle = 90 - sma_bend_start_angle; // Part of the bend before the climb starts

	for (segment = consecutive_pairs(path))
		hull()
			for (p = segment)
				translate([p[0], p[1], p[2]])
					sphere(d=p[3], $fn=arc_segments(p[3]/2));

	translate([0, 0, coax_z]) {
		translate([0, start_y, 0])
			rotate([90, 0, 0])
				linear_extrude(start_y - handle_bend_start_y)
					circle(d=coax_dia, $fn=arc_segments(coax_dia/2));

		if (level_bend_angle > 0.01)
			translate(handle_bend_center)
				rotate(-90 + sma_bend_start_angle)
					rotate_extrude(angle=level_bend_angle, $fn=arc_segments(handle_bend_radius + coax_dia/2))
						translate([handle_bend_radius, 0])
							circle(d=coax_dia, $fn=arc_segments(coax_dia/2));
	}
}

// Open space for soldering the coax to the two driver halves. It runs out through
// the top edge, with rounded inner corners and a rounded mouth. Over the coax groove it is
// only open down to the coax axis.
module feedpoint_recess() {
	translate([0, 0, channel_floor_thickness])
		linear_extrude(frame_thickness - channel_floor_thickness + 1, convexity = 4)
			pocket_2d();

	if (has_coax_groove)
		translate([0, 0, coax_z])
			linear_extrude(frame_thickness - coax_z + 1, convexity = 4)
				recess_slot_2d(0);
}

// The solder pocket with its mouth
module pocket_2d() {
	outside = 3;

	fillet_i(recess_mouth_radius) {
		recess_slot_2d(outside, pocket_inner_y);
		translate([-recess_width/2 - outside, frame_outer_y])
			square([recess_width + outside*2, outside]);
	}
}

// The recess without its rounded mouth: a slot with a rounded inner end that runs on
// past the frame's outer edge by overrun. It covers the coax groove too, unless bottom_y
// ends it at the solder pocket.
module recess_slot_2d(overrun, bottom_y = recess_inner_y) {
	fillet_o(recess_corner_radius)
		translate([-recess_width/2, bottom_y])
			square([recess_width, frame_outer_y + overrun - bottom_y]);
}

// Slope on the recess floor, running in the same direction as the divider and filling the
// recess from wall to wall. It stops at the frame's outer edge.
module feedpoint_ramp() {
	start_y = wire_inner_edge_y - ramp_length;
	sink = 0.01; // Overlaps the floor so that the two fuse
	profile = concat(
		[for (i = [0 : ramp_steps])
			let(t = i / ramp_steps)
			[start_y + ramp_length * t, ramp_height * smoothstep(t)]],
		[[frame_outer_y, ramp_height], [frame_outer_y, -sink], [start_y, -sink]]);

	translate([0, 0, channel_floor_thickness])
		intersection() {
			// Profile X runs along Y, profile Y up Z; the extrusion runs across X.
			rotate([90, 0, 90])
				linear_extrude(recess_width + 2, center = true)
					polygon(profile);
			translate([0, 0, -sink])
				linear_extrude(ramp_height + sink*2)
					pocket_2d();
		}
}

// Divider in the middle of the recess that keeps the two driver ends apart. It stands
// on the recess floor and runs from the frame's outer edge in past the driver wire.
module feedpoint_divider() {
	// Rounding wider than half the divider would erase it.
	rounding = min(edge_rounding, divider_width * 0.45);
	base_z = channel_floor_thickness - rounding; // The bottom rounding sinks into the floor

	translate([0, 0, base_z])
		rounded_extrude(frame_thickness - base_z, rounding)
			hull() {
				translate([0, divider_start_y + divider_width/2])
					circle(d=divider_width, $fn=arc_segments(divider_width/2));
				translate([-divider_width/2, frame_outer_y - divider_width/2])
					square([divider_width, divider_width/2]);
			}
}

// ===== FEEDPOINT CAP =====

// The recess slot grown or shrunk by grow. It runs on past the frame's outer edge,
// where the cap is trimmed.
module cap_outline_2d(grow = 0) {
	offset(r = grow, $fn=arc_segments(recess_corner_radius + abs(grow)))
		recess_slot_2d(3);
}

// Solid between the cap outline grown by grow_bottom at z_bottom and by grow_top at
// z_top; different amounts give a bevel
module cap_taper(z_bottom, z_top, grow_bottom, grow_top) {
	slice = 0.01;

	hull() {
		translate([0, 0, z_bottom])
			linear_extrude(slice)
				cap_outline_2d(grow_bottom);
		translate([0, 0, z_top - slice])
			linear_extrude(slice)
				cap_outline_2d(grow_top);
	}
}

// Everything on the recess side of end_y, between two heights
module cap_region(z_bottom, z_top, end_y = frame_outer_y) {
	reach = recess_width + cap_bevel + 1;

	translate([-reach, recess_inner_y - reach, z_bottom])
		cube([reach*2, end_y - recess_inner_y + reach, z_top - z_bottom]);
}

// Bevel cut around the top of the recess that the cap's edge sits in
module feedpoint_cap_seat() {
	cap_taper(frame_thickness - cap_bevel, frame_thickness, 0, cap_bevel);
	cap_taper(frame_thickness, frame_thickness + 1, cap_bevel, cap_bevel);
}

// The cap in place on the frame. A hollow plate stands above the front face, its bevelled
// rim sits in the seat, and two plugs close the recess mouth beside the divider. Over the
// coax groove the cap is solid and holds the coax down.
module feedpoint_cap() {
	fit = -cap_clearance;
	edge = cap_bevel + fit; // Outline of the plate, and of the rim where it meets the plate
	chamfer = min(cap_top_chamfer, cap_skin);
	rim_bottom_z = frame_thickness - cap_bevel;
	hollow_end_y = has_cap_plugs ? cap_plug_start_y : frame_outer_y + 1;

	intersection() {
		difference() {
			union() {
				cap_taper(rim_bottom_z, frame_thickness, fit, edge);
				cap_taper(frame_thickness, cap_top_z - chamfer, edge, edge);
				cap_taper(cap_top_z - chamfer, cap_top_z, edge, edge - chamfer);
				if (has_cap_plugs)
					cap_mouth_plugs();
				if (has_coax_groove)
					cap_coax_block();
			}

			// Room for the solder joints and the coax end, reaching up into the plate
			intersection() {
				translate([0, 0, rim_bottom_z - 1])
					linear_extrude(cap_ceiling_z - rim_bottom_z + 1)
						offset(r = fit - cap_rim_wall, $fn=arc_segments(recess_corner_radius))
							recess_slot_2d(3, pocket_inner_y);
				cap_region(rim_bottom_z - 1, cap_ceiling_z, hollow_end_y);
			}

			if (has_divider && has_cap_plugs)
				cap_divider_slot();
			if (has_coax_groove)
				cap_coax_groove();
			cap_wire_notches();
		}

		// Flush with the frame's outer edge
		cap_region(0, cap_top_z);
	}
}

// The two plugs that fill the recess mouth from its floor up to the plate
module cap_mouth_plugs() {
	bottom_z = mouth_floor_z + cap_vertical_clearance;

	intersection() {
		translate([0, 0, bottom_z])
			linear_extrude(frame_thickness - bottom_z, convexity = 4)
				offset(delta = -cap_clearance)
					pocket_2d();
		// From the plugs' inner end outwards
		translate([-recess_width, cap_plug_start_y, bottom_z])
			cube([recess_width*2, frame_outer_y - cap_plug_start_y + 1, frame_thickness - bottom_z]);
	}
}

// The block that fills the recess over the coax groove, from the coax axis up to the plate
module cap_coax_block() {
	bottom_z = coax_z + cap_vertical_clearance;

	intersection() {
		translate([0, 0, bottom_z])
			linear_extrude(frame_thickness - bottom_z)
				cap_outline_2d(-cap_clearance);
		cap_region(bottom_z, frame_thickness, pocket_inner_y);
	}
}

// Upper half of the coax tunnel, cut along the underside of the block
module cap_coax_groove() {
	length = coax_groove_length + recess_corner_radius + 1;

	translate([0, pocket_inner_y + recess_corner_radius, 0])
		rotate([90, 0, 0])
			linear_extrude(length)
				open_channel_2d(coax_dia, coax_z + cap_clearance); // Raised by the distance the cap can drop
}

// The divider stands up to the front face, between the two plugs
module cap_divider_slot() {
	width = divider_width + cap_clearance*2;

	translate([-width/2, cap_plug_start_y - 1, 0])
		cube([width, frame_outer_y - cap_plug_start_y + 2, frame_thickness + cap_vertical_clearance]);
}

// Arches where the driver wires pass under the rim on both sides
module cap_wire_notches() {
	width = wire_groove_dia + cap_clearance*2;
	length = recess_width + cap_bevel*2 + 2;

	translate([-length/2, E/2, 0])
		rotate([90, 0, 90])
			linear_extrude(length)
				open_channel_2d(width, wire_groove_z + cap_clearance); // Raised by the distance the cap can drop
}

// The cap turned over onto its flat top, centered, ready to print without supports
module feedpoint_cap_printable() {
	rotate([180, 0, 0])
		translate([0, -(recess_inner_y + frame_outer_y)/2, -cap_top_z])
			feedpoint_cap();
}

// ===== SKELETON CUTOUTS =====

// Full-depth openings along the wire and the braces; only the rails and bridges remain.
module skeleton_windows() {
	extrude_through_frame(convexity = 10) {
		fillet_o(cutout_radius)
			difference() {
				skeleton_ring_2d();
				skeleton_bridges_2d();
			}
		braces_windows_2d();
	}
}

// Band between the rails, minus the solid spine and handle root
module skeleton_ring_2d() {
	difference() {
		skeleton_band_edge_2d(skeleton_half_gap);
		skeleton_band_edge_2d(-skeleton_half_gap);

		square([spine_half_width*2, E + cross_span], center=true);
		translate([0, -E/2])
			square([handle_root_half_width*2, cross_span], center=true);
	}
}

// Rounded rectangle along the middle of the frame band, grown outwards by grow
module skeleton_band_edge_2d(grow) {
	segments = arc_segments(frame_corner_radius + abs(grow));

	offset(r = grow, $fn=segments)
		offset(r = frame_corner_radius, $fn=segments)
			square([A - frame_corner_radius*2, E - frame_corner_radius*2], center=true);
}

// One bridge, centered on the origin and running along local X
module bridge_2d() {
	square([bridge_width, cross_span], center=true);
}

module skeleton_bridges_2d() {
	each_wire_run()
		for (x = $bridge_centers)
			translate([x, 0])
				bridge_2d();

	corner_bridges_2d();
}

// The bridge at each corner: across the middle of the bend and square to the wire, or
// the whole bend when the corners are solid
module corner_bridges_2d() {
	corner_size = frame_corner_radius + frame_width + bridge_corner_margin;

	for (sx = [-1, 1], sy = [-1, 1])
		if (solid_corners)
			translate([sx*(corner_start_x + corner_size/2), sy*(corner_start_y + corner_size/2)])
				square(corner_size, center=true);
		else
			translate([sx*bridge_end_x, sy*bridge_end_y])
				rotate(atan2(sy, sx))
					translate([frame_corner_radius, 0])
						rotate(90)
							bridge_2d();
}

// Opens the rails between bridges, leaving a strip along the back and front faces
module skeleton_rail_openings() {
	if (rail_opening_height > 0)
		difference() {
			union() {
				wire_rail_openings();
				brace_rail_openings();
				if (!solid_corners)
					outer_rail_openings();
			}
			brace_rail_roots();
		}
}

// Carries the openings of the outer rail on past the start of each bend, up to the
// solid tip of the corner. Only the part outside the windows is cut, so the inner rail
// stays whole, and so does the corner bridge. A run too short for openings of its own,
// as on very small frames, gets none here either.
module outer_rail_openings() {
	reach = A + E; // Covers the frame from its center

	intersection() {
		each_wire_run()
			if ($rail_span[1] > $rail_span[0])
				for (span = open_spans($bridge_centers, $outer_rail_span[0], $outer_rail_span[1], min_rail_opening))
					rail_opening(span);

		extrude_through_frame(convexity = 4)
			difference() {
				square(reach*2, center=true);
				skeleton_band_edge_2d(skeleton_half_gap);
				corner_bridges_2d();
			}
	}
}

// The spine, the handle root with its fillets and the free tail tips stay full height.
module wire_rail_openings() {
	each_wire_run()
		for (span = open_spans($bridge_centers, $rail_span[0], $rail_span[1], min_rail_opening))
			rail_opening(span);
}

// One rounded window through both rails, spanning [start, end] along local X
module rail_opening(span) {
	length = span[1] - span[0];
	translate([span[0], 0, rail_height])
		rotate([90, 0, 0])
			linear_extrude(cross_span, center=true)
				fillet_o(min(cutout_radius, rail_opening_height/2, length/2) - 0.001)
					square([length, rail_opening_height]);
}

// Upside-down U arches under the bridges, between the rails. Being arched, they
// print without supports. When the wire groove sits too close to the back face
// there is no room for an arch, and the bridges stay solid.
module bridge_arches() {
	if (has_bridge_arches) {
		each_wire_run()
			bridge_arch_run($bridge_centers, $arch_span[0], $arch_span[1], skeleton_half_gap);

		if (has_brace_windows)
			brace_place()
				bridge_arch_run(brace_bridges, bridge_width, brace_length - bridge_width, brace_half_gap);
	}
}

// One cutter under all the bridges of a run along local X. Between the bridges it
// only passes through the open windows, and it stays within [start, end].
module bridge_arch_run(centers, start, end, half_width) {
	margin = bridge_width/2 + 0.5;

	from = len(centers) > 0 ? max(start, centers[0] - margin) : end;
	to = len(centers) > 0 ? min(end, centers[len(centers) - 1] + margin) : end;

	if (to > from) {
		translate([from, 0, 0])
			rotate([90, 0, 90])
				linear_extrude(to - from)
					scale([half_width, bridge_arch_height]) // The lower half lies below the back face
						circle(r=1, $fn=arc_segments(max(half_width, bridge_arch_height)));
	}
}

// ===== BRACES =====

// Braces are built like the wire frame, with rails, windows and bridges, but with
// no groove. Their layout is under SKELETON LAYOUT.

// Places a child on both braces. Local X runs along the brace from the reflector
// to the driver, starting at the reflector's inner edge.
module brace_place() {
	if (has_braces)
		mirror_x()
			translate([brace_x, -E/2 + frame_width/2])
				rotate(90)
					children();
}

// Straight band that widens through an S-curve at each end. The ends run a
// little into the inner rails so that the parts fuse.
module braces_outline_2d() {
	steps = 8;
	overlap = rail_width/2;
	extra = (brace_end_width - brace_width) / 2;
	flare = [for (i = [0 : steps])
		let(t = i/steps) [t * brace_flare, brace_width/2 + extra * smoothstep(1 - t)]];
	edge = concat(
		[[-overlap, brace_end_width/2]],
		flare,
		[for (i = [steps : -1 : 0]) [brace_length - flare[i].x, flare[i].y]],
		[[brace_length + overlap, brace_end_width/2]]
	);

	brace_place()
		polygon(concat(edge, [for (i = [len(edge) - 1 : -1 : 0]) [edge[i].x, -edge[i].y]]));
}

// Windows of both braces, between the rails and bridges
module braces_windows_2d() {
	if (has_brace_windows)
		brace_place()
			fillet_o(min(cutout_radius, brace_half_gap - 0.01))
				difference() {
					translate([bridge_width, -brace_half_gap])
						square([brace_length - bridge_width*2, brace_half_gap*2]);
					for (s = brace_bridges)
						translate([s, 0])
							bridge_2d();
				}
}

// Opens the brace rails between bridges. The widened ends stay solid.
module brace_rail_openings() {
	brace_place()
		for (span = open_spans(brace_bridges, brace_flare, brace_length - brace_flare))
			rail_opening(span);
}

// Keeps the inner rail of the wire frame solid where a brace joins it. The wire
// frame's bridges and windows are not affected.
module brace_rail_roots() {
	reach = 2;

	extrude_through_frame()
		brace_place()
			for (s = [-rail_width, brace_length - reach])
				translate([s, -brace_end_width/2])
					square([rail_width + reach, brace_end_width]);
}

// ===== SMA PORT =====

// The end of the handle, lofted through its cross-sections from the plain handle
// to the arch around the port
module sma_head() {
	for (segment = consecutive_pairs(sma_head_stations))
		hull()
			for (station = segment)
				translate([station[0], station[1], 0])
					rotate(station[2])
						rotate([90, 0, 90])
							linear_extrude(0.001)
								sma_head_section(station[3], station[4]);
}

// Cross-section at blend b: a rectangle with rounded corners. The top corners become
// a full arch at the port; the bottom corners keep the frame's edge rounding over a
// flat bottom. The inset lifts the bottom as well, so the tip rounds over at the bed too.
module sma_head_section(b, inset) {
	half_width = sma_head_width_at(b)/2 - inset;
	height = sma_head_height_at(b) - inset;
	corner = max(0.01, edge_rounding + (sma_head_width/2 - edge_rounding) * b - inset);
	corner_y = height - corner;
	bottom_corner = max(0.01, edge_rounding - inset);
	bottom_corner_y = inset + bottom_corner;

	polygon(concat(
		arc_points([-half_width + bottom_corner, bottom_corner_y], bottom_corner, 180, 270),
		arc_points([half_width - bottom_corner, bottom_corner_y], bottom_corner, 270, 360),
		arc_points([half_width - corner, corner_y], corner, 0, 90),
		arc_points([-half_width + corner, corner_y], corner, 90, 180)
	));
}

// Plain port for the plug's static body; coax_tunnel() continues behind it
module sma_port() {
	translate([handle_tip_x - 1, handle_end_y, sma_axis_z])
		rotate([0, 90, 0])
			cylinder(d=sma_body_dia, h=sma_port_end_x - handle_tip_x + 1, $fn=arc_segments(sma_body_dia/2));
}

// Round cut along the plug's axis, between two distances from the handle end
module sma_axial_cut(dia, from, to) {
	translate([handle_tip_x + from, handle_end_y, sma_axis_z])
		rotate([0, 90, 0])
			cylinder(d=dia, h=to - from, $fn=arc_segments(dia/2));
}

// Room for the plug with its crimped cable. What is left between the collar and the
// ferrule is the wall that holds the plug in both directions. When open, the plug can be
// laid in from the front.
module sma_cradle(open = false) {
	sma_cradle_cut(sma_body_dia, -1, sma_collar_seat, open);
	sma_cradle_cut(sma_neck_dia + sma_fit_clearance, sma_collar_seat - 0.01, sma_wall_end + 0.01, open);
	sma_cradle_cut(sma_ferrule_pocket_dia, sma_wall_end, sma_depth, open);
}

module sma_cradle_cut(dia, from, to, open) {
	sma_axial_cut(dia, from, to);
	if (open)
		translate([handle_tip_x + from, handle_end_y - dia/2, sma_axis_z])
			cube([to - from, dia, sma_head_height]);
}

// Extrudes a profile along the ferrule, where the cover has its legs. Profile X points
// across the handle and profile Y up; the profile is mirrored to both sides.
module sma_leg_sweep(clearance) {
	translate([handle_tip_x + sma_wall_end + clearance, handle_end_y, 0])
		rotate([90, 0, 90])
			linear_extrude(sma_depth - sma_wall_end - clearance*2, convexity = 4)
				mirror_x()
					children();
}

// The space of the cover, less the clearance: everything above the split, and the legs
module sma_cover_region(clearance) {
	reach = sma_head_width;
	inner = sma_core_half_width + clearance;
	bottom_z = sma_leg_bottom_z + clearance;
	lead_in = clearance > 0 ? 0 : sma_hook_depth + 0.1; // Slope on top of the core that guides the hooks

	translate([handle_tip_x - 1, handle_end_y - reach, sma_split_z + clearance])
		cube([sma_depth + 1 - clearance, reach*2, sma_head_height]);

	sma_leg_sweep(clearance)
		polygon([[inner, bottom_z], [reach, bottom_z], [reach, sma_split_z + clearance + 0.01],
		         [inner - lead_in, sma_split_z + clearance + 0.01], [inner, sma_split_z - lead_in]]);
}

// Hooks on the inside of the legs, and the grooves they catch in. The upper slope is the
// steeper one: it holds the cover and pulls it down.
module sma_hooks(clearance = 0) {
	outer = sma_core_half_width + clearance;
	bottom_z = sma_leg_bottom_z + clearance;
	tip_z = sma_leg_bottom_z + sma_hook_entry;

	sma_leg_sweep(clearance)
		polygon([[outer + 0.01, bottom_z], [outer, bottom_z], [outer - sma_hook_depth, tip_z],
		         [outer, tip_z + sma_hook_hold], [outer + 0.01, tip_z + sma_hook_hold]]);
}

// Notches in the sides of the handle for a fingernail or a small screwdriver
module sma_pry_notches() {
	mid_x = handle_tip_x + (sma_wall_end + sma_depth)/2;

	for (side = [-1, 1])
		translate([mid_x, handle_end_y + side*sma_head_width/2, sma_leg_bottom_z - sma_pry_height/2 + 0.005])
			cube([sma_pry_length, sma_leg_thickness*1.6, sma_pry_height + 0.01], center = true);
}

// The upper part of the handle end, with legs that click onto the cradle
module sma_cover() {
	difference() {
		union() {
			intersection() {
				sma_head();
				sma_cover_region(sma_cover_clearance);
			}
			sma_hooks(sma_cover_clearance);
		}
		sma_cradle();
	}
}

// The cover standing on its inner end, ready to print without supports. The legs then bend
// along the layers instead of across them.
module sma_cover_printable() {
	if (has_sma_cover)
		rotate([0, 90, 0])
			translate([-(handle_tip_x + sma_depth - sma_cover_clearance), -handle_end_y, -sma_axis_z])
				sma_cover();
}

// ===== DIAGNOSTICS =====

function round_to(x, digits = 2) = round(x * pow(10, digits)) / pow(10, digits);

wire_dia_wl_text = str(round_to(wire_dia_wl, 6), " λ");

module warn_if(condition, message, hints = []) {
	if (condition) {
		echo(str("⚠ WARNING: ", message));
		for (hint = hints)
			echo(str("   ", hint));
	}
}

module report_dimensions() {
	report_antenna();
	echo("");
	report_wire_lengths();
	echo("");
	report_frame();

	echo("");
	report_feedpoint();

	if (has_sma) {
		echo("");
		report_sma_port();
	}
}

module report_antenna() {
	echo("=== MOXON CALCULATOR RESULTS ===");
	echo(str("Design frequency: ", freq_mhz, " MHz"));
	echo(str("Calculated at (with correction factor): ", round_to(calculation_freq_mhz), " MHz"));
	echo(str("Wire diameter: ", wire_dia_mm, " mm (", wire_dia_wl_text, ")"));
	echo("");
	echo("Calculated dimensions:");
	echo(str("A (width): ", round_to(A), " mm (", round_to(A/wavelength, 3), " λ)"));
	echo(str("B (driver tail): ", round_to(B), " mm"));
	echo(str("C (gap): ", round_to(C), " mm"));
	echo(str("D (reflector tail): ", round_to(D), " mm"));
	echo(str("E (depth): ", round_to(E), " mm (", round_to(E/wavelength, 3), " λ)"));
	echo("");
	echo("Additional info:");
	echo(str("Wavelength at calculated frequency: ", round_to(wavelength), " mm"));
	echo(str("Compactness: ", round(A/wavelength * 200), "% of dipole width"));
	echo(str("Wire diameter valid: ", diameter_valid ? "✓" : "⚠"));

	warn_if(!diameter_valid,
		"Wire diameter outside validated range!",
		["Formulas valid for diameters 1E-5 to 1E-2 wavelengths",
		 str("Current: ", wire_dia_wl_text)]);
}

module report_wire_lengths() {
	echo(str("Wire lengths (along the groove centerline, ",
	         round_to(wire_bend_radius), " mm bends):"));
	echo(str("Reflector (one piece): ", round_to(reflector_wire_length), " mm"));
	echo(str("Driver, to coax (2 halves, ending ", round_to(driver_end_gap), " mm apart at the feedpoint",
	         has_divider ? ", either side of the divider" : "", "): ",
	         round_to(driver_half_wire_length), " mm each, ",
	         round_to(driver_wire_length), " mm together"));
	echo(str("All antenna wire: ", round_to(driver_wire_length + reflector_wire_length), " mm"));

	warn_if(shortest_tail <= wire_bend_radius,
		str("The ", round_to(wire_bend_radius), " mm wire bends are longer than the shortest tail (",
			round_to(shortest_tail), " mm), so they run into the gap between the tails!"),
		["Reduce wire_bend_ratio or use thinner wire."]);

	warn_if(corner_groove_wall < min_groove_wall,
		str("Only ", round_to(corner_groove_wall), " mm of plastic holds the wire at the inside of the bends!"),
		["Increase frame_width or reduce wire_bend_ratio."]);
}

module report_frame() {
	// The coax tunnel lies below the wire groove, so the groove alone decides this.
	channels_fully_embedded = wire_groove_bottom_z + wire_groove_dia < frame_thickness;

	echo("Frame:");
	echo(str("Frame thickness: ", round_to(frame_thickness), " mm"));
	echo(str("Wire/coax channel depths: ", round_to(frame_thickness - wire_groove_z), " / ",
	         round_to(frame_thickness - coax_z), " mm"));
	echo(str("Cables fully recessed below front face: ", channels_fully_embedded ? "✓" : "⚠"));
	echo(str("Open width between rails: ", round_to(skeleton_half_gap*2), " mm"));
	echo(str("Spine width: ", round_to(spine_half_width*2), " mm",
		spine_half_width*2 > spine_width ? " (widened to fit the feedpoint recess)" : ""));
	if (handle_enabled)
		echo(str("Handle width: ", round_to(handle_body_width), " mm",
		         handle_body_width > handle_width ? " (widened to fit the feedpoint recess)" : ""));
	echo(str("Braces: ", has_braces ? str("at ±", round_to(brace_x), " mm")
	                                : "none, no room beside the handle root"));
	echo(str("Arch under the bridges: ",
	         has_bridge_arches ? str(round_to(bridge_arch_height), " mm high") : "none, no room below the wire groove"));

	warn_if(skeleton_half_gap <= wire_groove_dia/2,
		"The wire groove is wider than the opening between the rails!",
		["Reduce rail_width or increase frame_width."]);

	// rounded_extrude() insets the outline by the rounding, which erases narrower bands.
	narrowest_part = min(frame_thickness, frame_width, has_braces ? brace_width : frame_width);
	warn_if(edge_rounding*2 >= narrowest_part,
		str("edge_rounding is too large for the ", round_to(narrowest_part), " mm narrowest part of the frame!"),
		[str("Set edge_rounding below ", round_to(narrowest_part/2), " mm.")]);

	warn_if(handle_enabled && handle_length < handle_bend_radius,
		str("The handle bend alone reaches ", round_to(handle_bend_radius),
			" mm, so the handle is longer than handle_length!"),
		["Increase handle_length or reduce handle_bend_radius."]);

	warn_if(coax_enabled && handle_bend_radius < coax_dia * coax_min_bend_ratio,
		"The coax bends too tightly around the handle bend!",
		[str("Set handle_bend_radius to at least ", round_to(coax_dia * coax_min_bend_ratio), " mm.")]);
}

module report_feedpoint() {
	echo("Feedpoint:");
	echo(str("Recess: ", round_to(recess_width), " mm wide, ",
	         round_to(channel_floor_thickness), " mm bottom cover"));
	echo(str("Coax groove: ", has_coax_groove
		? str(round_to(coax_groove_length), " mm between the solder pocket and the tunnel, ",
		      feedpoint_cap ? "upper half in the cap" : "open to the front")
		: "none"));
	echo(str("Ramp: ", has_ramp
		? str("rises ", round_to(ramp_height), " mm to the wire groove over ", round_to(ramp_length), " mm")
		: "none"));
	echo(str("Divider: ", has_divider
		? str(round_to(divider_width), " mm thick, ", round_to(divider_length), " mm long, ",
		      round_to(divider_reach), " mm past the wire")
		: "none"));

	echo(str("Cap: ", feedpoint_cap
		? str(round_to(recess_width + cap_bevel*2), " x ",
		      round_to(frame_outer_y - recess_inner_y + cap_bevel), " mm, stands ",
		      round_to(cap_height), " mm above the front face, ",
		      round_to(cap_wire_headroom), " mm of room above the driver wire, ",
		      has_cap_plugs ? "closes the recess mouth" : "leaves the recess mouth open",
		      "; set part to \"feedpoint_cap\" to export it")
		: "no seat"));
	warn_if(part != "frame" && !feedpoint_cap,
		"The frame has no seat for the feedpoint cap!",
		["Enable feedpoint_cap."]);

	warn_if(feedpoint_reach > recess_reach_limit,
		str("The feedpoint recess was shortened to ", round_to(recess_reach_limit),
			" mm to stay clear of the reflector!"),
		[str("Set feedpoint_reach to ", round_to(recess_reach_limit), " mm or less.")]);

	clearance_text = str(" to leave ", round_to(pocket_flat_floor),
	                     " mm of flat floor where the coax enters the pocket!");

	warn_if(feedpoint_ramp_length > 0 && ramp_height > 0 && feedpoint_ramp_length > pocket_free_length,
		pocket_free_length > 0
			? str("The feedpoint ramp was shortened to ", round_to(ramp_length), " mm", clearance_text)
			: "The feedpoint ramp was left out, the recess is too short for it!",
		pocket_free_length > 0
			? [str("Set feedpoint_ramp_length to ", round_to(pocket_free_length), " mm or less.")]
			: []);

	warn_if(has_divider && feedpoint_divider_reach > max(0, pocket_free_length),
		pocket_free_length > 0
			? str("The feedpoint divider was shortened to reach ", round_to(divider_reach),
			      " mm past the wire", clearance_text)
			: "The feedpoint divider was shortened to end at the driver wire, the recess is too short to leave flat floor for the coax!",
		[str("Set feedpoint_divider_reach to ", round_to(pocket_free_length), " mm or less.")]);

	warn_if(has_divider && feedpoint_divider_reach < 0,
		"The feedpoint divider was lengthened to reach the driver wire, so that it separates the wire ends!",
		["Set feedpoint_divider_reach to 0 or more."]);

	warn_if(feedpoint_divider && !has_divider,
		"The feedpoint divider was left out, the feed gap is too narrow for it!",
		[str("Set feed_gap to at least ", round_to(divider_min_feed_gap), " mm.")]);

	warn_if(driver_end_gap <= 0,
		"The two driver halves touch at the feedpoint and short the coax!",
		["Increase feed_gap or enable feedpoint_divider."]);

	// With the divider the ends are already as close as they can be.
	warn_if(!has_divider && driver_end_gap > wavelength * max_feed_gap_wl,
		str("The driver ends are ", round_to(driver_end_gap), " mm apart (",
			round_to(driver_end_gap / wavelength, 3), " λ), which shifts the resonance and the match!"),
		["Reduce feed_gap or enable feedpoint_divider."]);
}

module report_sma_port() {
	echo("SMA port:");
	echo(has_sma_cover
		? str("Split end: ", round_to(sma_depth), " mm long, ", round_to(sma_wall_end - sma_collar_seat),
		      " mm wall between the collar and the ferrule, cover clicks on; set part to \"sma_cover\" to export the cover")
		: str("Port: ", round_to(sma_body_dia), " mm diameter, ", round_to(sma_port_depth), " mm deep"));
	echo(str("Handle end at the port: ", round_to(sma_head_width), " mm wide, ",
	         round_to(sma_head_height), " mm thick, blended over ",
	         round_to(sma_cable_run - sma_blend_start), " mm"));

	if (coax_enabled) {
		echo(str("Cable behind port: rises ", round_to(sma_cable_rise), " mm over ",
		         round_to(sma_cable_run), " mm, level at both ends, ",
		         round_to(sma_cable_bend_radius, 0), " mm bend radius"));
		echo(str("Groove behind port: narrows from ", round_to(sma_port_end_dia), " to ",
		         round_to(coax_dia), " mm over ", round_to(sma_cable_run), " mm"));

		warn_if(sma_cable_rise > 0 && sma_cable_bend_radius < coax_dia * coax_min_bend_ratio,
			"The cable bends too tightly on its way to the SMA port!",
			["Increase handle_length, or reduce handle_bend_radius or sma_port_depth."]);

		warn_if(sma_cable_cover < sma_min_cable_cover,
			str("Only ", round_to(sma_cable_cover), " mm of plastic around the groove behind the port!"),
			["Increase handle_length or sma_wall."]);
	}

	warn_if(sma_cover && !has_sma_cover,
		"The straight end of the handle is too short for the split SMA end, so it has the plain port!",
		[str("Set handle_length to at least ", round_to(handle_bend_radius + sma_cradle_depth), " mm.")]);
	warn_if(part == "sma_cover" && !has_sma_cover, "There is no SMA cover to export!");

	warn_if(sma_port_end_x < handle_tip_x + sma_depth,
		"The SMA port would run into the handle bend, so it was shortened!",
		["Increase handle_length, or reduce handle_bend_radius or sma_port_depth."]);
}

// ===== GEOMETRY HELPERS =====

function smoothstep(t) = t*t*(3 - 2*t);

// Each element of a list paired with the next one
function consecutive_pairs(list) = [for (i = [0 : len(list) - 2]) [list[i], list[i + 1]]];

// Points along a circular arc, every 7.5 degrees
function arc_points(center, r, from, to) = [for (a = [from : 7.5 : to]) center + r * [cos(a), sin(a)]];

// Evenly spaced positions strictly between start and end, at most pitch apart
function span_positions(start, end, pitch) =
	let(spans = max(1, ceil(abs(end - start) / pitch)))
	spans < 2 ? [] : [for (i = [1 : spans - 1]) start + (end - start) * i / spans];

// Keeps the children and adds their mirror image across the Y axis
module mirror_x() {
	children();
	mirror([1, 0, 0]) children();
}

// Places a child once along every straight wire run on both halves of the frame, with
// local X running along the wire. The child reads $bridge_centers, $rail_span, $arch_span
// and $outer_rail_span.
module each_wire_run() {
	mirror_x()
		for (run = wire_runs) {
			$bridge_centers = run[2];
			$rail_span = run[3];
			$arch_span = run[4];
			$outer_rail_span = run[5];

			translate(run[0])
				rotate(run[1])
					children();
		}
}

// Extrudes a 2D shape into a cutter that passes through the whole frame
module extrude_through_frame(convexity = 2) {
	translate([0, 0, -1])
		linear_extrude(frame_thickness + 2, convexity = convexity)
			children();
}

// Extrudes a 2D shape with the same small roundover on its top and bottom edges.
// The top and bottom faces stay flat, at z = height and z = 0. With no rounding it is
// a plain extrusion, which renders much faster and makes a much smaller file.
module rounded_extrude(height, rounding = edge_rounding) {
	sphere_fn = 16;
	// A polygon sphere has no poles: its lowest and highest rings sit this far from the center.
	flat_reach = rounding * cos(90 / floor((sphere_fn + 1) / 2));

	if (rounding > 0)
		translate([0, 0, flat_reach])
			minkowski() {
				linear_extrude(height - 2 * flat_reach)
					offset(-rounding, $fn=arc_segments(rounding))
						children();
				sphere(r=rounding, $fn=sphere_fn);
			}
	else
		linear_extrude(height)
			children();
}

// Segments that keep a circle of radius r within arc_tolerance, up to max_arc_segments.
// Every curve sets its own $fn from this, so that none inherits one meant for another radius.
function arc_segments(r) =
	min(max_arc_segments, 4 * ceil(45 / acos(1 - arc_tolerance / max(r, 0.05))));

// Side view of a cutter for a round channel that is open towards the back face: the upper
// half of a circle around axis_z, carried straight down to z = 0
module open_channel_2d(dia, axis_z) {
	hull() {
		translate([0, axis_z])
			circle(d=dia, $fn=arc_segments(dia/2));
		translate([-dia/2, 0])
			square([dia, axis_z]);
	}
}

// Rounds the convex corners of a 2D shape
module fillet_o(r) {
	offset(r, $fn=arc_segments(r)) offset(delta = -r) children();
}

// Rounds the concave corners of a 2D shape
module fillet_i(r) {
	offset(r = -r, $fn=arc_segments(r)) offset(delta = r) children();
}
