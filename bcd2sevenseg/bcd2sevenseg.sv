module bcd2sevenseg (
	input logic [9:0]	bin,
	output logic [6:0] 	sevenseg0,
	output logic [6:0] 	sevenseg1,
	output logic [6:0] 	sevenseg2,
	output logic [6:0] 	sevenseg3
);

	logic [3:0] thousands;
	logic [3:0] hundreds;
	logic [3:0] tens;
	logic [3:0] ones;
	
	bin2bcd bin2bcd (bin, thousands, hundreds, tens, ones);

	sevenseg_deco deco0 (.bcd(ones), .sevenseg(sevenseg0));
	sevenseg_deco deco1 (.bcd(tens), .sevenseg(sevenseg1));
	sevenseg_deco deco2 (.bcd(hundreds), .sevenseg(sevenseg2));
	sevenseg_deco deco3 (.bcd(thousands), .sevenseg(sevenseg3));

endmodule