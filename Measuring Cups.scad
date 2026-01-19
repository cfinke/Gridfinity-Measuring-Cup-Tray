/**
 * A tray for four steel Kitchenaid measuring cups.
 */

$fs = 0.5;
$fa = 1;

// How many millimeters of play should be given around handles and cups?
cup_play = 1;

// How wide are the cup handles?
handle_width = 18;

// The handles bend and run parallel to the top of the cup, but X mm above the edge of the cup.
handle_offset = 10;

// What should the roundover radius be for the indent for the handles?
handle_roundover_width = 3;

// The cup diameters
cup_diameters = [ 85, 79, 71, 64 ];

// The handle lengths
handle_lengths = [ 65, 67, 71, 77 ];

// The x-position of each cup.
center_x_values = [ 46, 105.5, 162.5, 216 ];

// How much of the bottom of solid gridfinity bin should be left to build our tray on?
gridfinity_base_height = 6;

// How tall should the circular bump be that holds each cup in place?
cup_bump_height = 6;

// What should the roundover radius be for the cup bump?
cup_bump_edge_radius = 1;

// How wide should the circular bump be?
cup_bump_width = 3;

module end_customizable_options() {}

total_width = 6 * 42;
total_height = 4 * 42;

color( "gray" ) difference() {
	union() {
		difference() {
			import( "assets/Solid 4x6x7.stl" ); // An STL of a 4x6 solid bin that is 7 units high.

			// Cut it down to the minimum height.
			translate( [ 0, 0, gridfinity_base_height + handle_offset ] ) cylinder( d = 1000, h = 1000 );
		}

		for ( idx = [ 0 : len( cup_diameters ) - 1 ] ) {
			for ( idx = [ 0 : len( cup_diameters ) - 1 ] ) {
				let ( cuptangle_width = cup_diameters[idx], cuptangle_height = cup_diameters[idx] + handle_lengths[idx] ) {
					// Now center it in the idx'th spot.
					translate( [ center_x_values[idx], 0, 0] ) {
						// Now center it at the left edge.
						translate( [ -( total_width / 2 ), 0, 0 ] ) {
							rotate( [ 0, 0, ( idx % 2 == 1 ? 180 : 0 ) ] ) {
								// It's currently centered vertically on the cup, but we want it centered on the cuptangle (cup boundary rectangle).
								translate( [ 0, -( cup_diameters[idx] / 2 ) + ( cuptangle_height / 2 ), 0 ] ) {
									addition_for_cup( idx );
								}
							}
						}
					}
				}
			}
		}
	}

	for ( idx = [ 0 : len( cup_diameters ) - 1 ] ) {
		let ( cuptangle_width = cup_diameters[idx], cuptangle_height = cup_diameters[idx] + handle_lengths[idx] ) {
			// Now center it in the idx'th spot.
			translate( [ center_x_values[idx], 0, 0 ] ) {
				// Now center it at the left edge.
				translate( [ -( total_width / 2 ), 0, 0 ] ) {
					rotate( [ 0, 0, ( idx % 2 == 1 ? 180 : 0 ) ] ) {
						// It's currently centered on the cup, but we want it centered on the cuptangle (cup boundary rectangle).
						translate( [ 0, -( cup_diameters[idx] / 2 ) + ( cuptangle_height / 2 ), 0 ] ) {
							subtraction_for_cup( idx );
						}
					}
				}
			}
		}
	}
}

// Any additions to the solid bin that each cup needs.
module addition_for_cup( idx ) {
	let( real_bump_edge_radius = min( cup_bump_edge_radius, cup_bump_height - 0.0001, cup_bump_width / 2 - 0.0001 ) ) {
		translate( [ 0, 0, gridfinity_base_height ] ) {
			difference() {
				intersection() {
					cylinder( d = cup_diameters[idx] * 2, h = handle_offset + cup_bump_height );

					minkowski() {
						linear_extrude( handle_offset + cup_bump_height - real_bump_edge_radius ) {
							difference() {
								circle( d = cup_diameters[idx] - cup_play - ( 2 * real_bump_edge_radius ) );
								circle( d = cup_diameters[idx] - cup_play + ( 2 * real_bump_edge_radius ) - ( cup_bump_width * 2 ) );
							}
						}

						sphere( r = real_bump_edge_radius );
					}
				}

				translate( [ 0, total_height, 0 ] ) rotate( [ 90, 0, 0 ] ) linear_extrude( total_height * 2 ) {
					rounded_out_rectangle( handle_width + cup_play * 2 + ( 2 * handle_roundover_width ), handle_offset + cup_bump_height, handle_roundover_width );
				}
			}
		}
	}
}

// Any differences from the solid bin that each cup needs.
module subtraction_for_cup( idx ) {
	translate( [ 0, 0, gridfinity_base_height ] ) {
		// Remove the space for the handle (and a space on the end of the cup for a fingerhold).
		translate( [ 0, total_height, 0 ] ) {
			rotate( [ 90, 0, 0 ] ) linear_extrude( total_height * 2 ) rounded_out_rectangle( handle_width + ( cup_play * 2 ), handle_offset, handle_roundover_width );
		}

		// Remove the inside of the measuring cup bump.
		cylinder( d = cup_diameters[ idx ] - ( cup_bump_width * 2 ), h = handle_offset + cup_bump_height );
	}
}

// A rectangle that opens up at the top, expanding its width by 2 * roundover_radius
module rounded_out_rectangle( width, height, roundover_radius ) {
	translate( [ -width / 2, 0, 0 ] ) {
		square( [ width, height ] );

		translate( [ -roundover_radius, height - roundover_radius ] ) {
			difference() {
				square( roundover_radius );
				circle( roundover_radius );
			}
		}

		translate( [ width, height - roundover_radius ] ) {
			difference() {
				square( roundover_radius );
				translate( [ roundover_radius, 0 ] ) circle( roundover_radius );
			}
		}
	}
}
