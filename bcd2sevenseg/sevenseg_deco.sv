module sevenseg_deco(
	input logic [3:0]		bcd,
	output logic [6:0]	sevenseg
);

	always_comb begin
		case(bcd)
			4'b0000: sevenseg = 7'b100_0000;
			4'b0001: sevenseg = 7'b111_1001;
			4'b0010: sevenseg = 7'b010_0100;
			4'b0011: sevenseg = 7'b011_0000;
			4'b0100: sevenseg = 7'b001_1001;
			4'b0101: sevenseg = 7'b001_0010;
			4'b0110: sevenseg = 7'b000_0010;
			4'b0111: sevenseg = 7'b111_1000;
			4'b1000: sevenseg = 7'b000_0000;
			4'b1001: sevenseg = 7'b001_1000;
			default: sevenseg = 7'b011_1111;
		endcase
	end

endmodule