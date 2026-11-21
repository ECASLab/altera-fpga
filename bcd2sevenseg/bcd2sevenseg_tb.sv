`timescale 1ps / 1ps

module bcd2sevenseg_tb;

	// Seven-segment encoding for digits 0-9 (from sevenseg_deco logic)
	localparam logic [6:0] SEVENSEG_TABLE [0:15] = '{
		7'b100_0000,  // 0
		7'b111_1001,  // 1
		7'b010_0100,  // 2
		7'b011_0000,  // 3
		7'b001_1001,  // 4
		7'b001_0010,  // 5
		7'b000_0010,  // 6
		7'b111_1000,  // 7
		7'b000_0000,  // 8
		7'b001_1000,  // 9
		7'b011_1111,  // default for 10-15
		7'b011_1111,
		7'b011_1111,
		7'b011_1111,
		7'b011_1111,
		7'b011_1111
	};

	// Test signals
	logic [9:0] bin;
	logic [6:0] sevenseg0, sevenseg1, sevenseg2, sevenseg3;
	
	// Expected values
	logic [3:0] expected_thousands, expected_hundreds, expected_tens, expected_ones;
	logic [6:0] expected_seg0, expected_seg1, expected_seg2, expected_seg3;
	
	// Test counters
	int pass_count = 0;
	int fail_count = 0;
	int test_count = 0;

	// Instantiate DUT
	bcd2sevenseg dut (
		.bin(bin),
		.sevenseg0(sevenseg0),
		.sevenseg1(sevenseg1),
		.sevenseg2(sevenseg2),
		.sevenseg3(sevenseg3)
	);

	// Function to convert binary to BCD digits for reference
	function void bin_to_bcd(input logic [9:0] binary, output logic [3:0] thousands, 
	                           output logic [3:0] hundreds, output logic [3:0] tens, 
	                           output logic [3:0] ones);
		automatic int temp = binary;
		thousands = (temp / 1000) % 10;
		hundreds  = (temp / 100) % 10;
		tens      = (temp / 10) % 10;
		ones      = temp % 10;
	endfunction

	// Auto-validation function
	function logic validate_test(logic [9:0] input_val, logic [6:0] seg0, seg1, seg2, seg3,
	                               logic [3:0] thou, hund, tens, ones);
		automatic logic result = 1'b1;
		automatic logic [6:0] exp_seg0, exp_seg1, exp_seg2, exp_seg3;
		
		exp_seg0 = SEVENSEG_TABLE[ones];
		exp_seg1 = SEVENSEG_TABLE[tens];
		exp_seg2 = SEVENSEG_TABLE[hund];
		exp_seg3 = SEVENSEG_TABLE[thou];
		
		if (seg0 !== exp_seg0) begin
			$display("FAIL @ bin=%4d: sevenseg0 mismatch. Got 7'b%07b, Expected 7'b%07b (ones=%d)", 
			         input_val, seg0, exp_seg0, ones);
			result = 1'b0;
		end
		
		if (seg1 !== exp_seg1) begin
			$display("FAIL @ bin=%4d: sevenseg1 mismatch. Got 7'b%07b, Expected 7'b%07b (tens=%d)", 
			         input_val, seg1, exp_seg1, tens);
			result = 1'b0;
		end
		
		if (seg2 !== exp_seg2) begin
			$display("FAIL @ bin=%4d: sevenseg2 mismatch. Got 7'b%07b, Expected 7'b%07b (hundreds=%d)", 
			         input_val, seg2, exp_seg2, hund);
			result = 1'b0;
		end
		
		if (seg3 !== exp_seg3) begin
			$display("FAIL @ bin=%4d: sevenseg3 mismatch. Got 7'b%07b, Expected 7'b%07b (thousands=%d)", 
			         input_val, seg3, exp_seg3, thou);
			result = 1'b0;
		end
		
		return result;
	endfunction

	// Main test procedure
	initial begin
		$display("====================================");
		$display("BCD2SEVENSEG Comprehensive Test");
		$display("====================================");
		$display("Testing all 1024 possible input values (0-1023)");
		$display("");
		
		// Test all 1024 possible 10-bit values
		for (int i = 0; i < 1024; i++) begin
			bin = i;
			#1;  // Allow combinational logic to settle
			
			bin_to_bcd(i, expected_thousands, expected_hundreds, expected_tens, expected_ones);
			test_count++;
			
			if (validate_test(i, sevenseg0, sevenseg1, sevenseg2, sevenseg3,
			                  expected_thousands, expected_hundreds, expected_tens, expected_ones)) begin
				pass_count++;
				// Print every 100th passing test for progress indication
				if ((i % 100) == 0 && i > 0) begin
					$display("PASS @ bin=%4d (output shows digits: %d%d%d%d)", 
					         i, expected_thousands, expected_hundreds, expected_tens, expected_ones);
				end
			end else begin
				fail_count++;
			end
		end
		
		$display("");
		$display("====================================");
		$display("TEST SUMMARY");
		$display("====================================");
		$display("Total tests:  %0d", test_count);
		$display("Passed:       %0d", pass_count);
		$display("Failed:       %0d", fail_count);
		$display("Pass rate:    %0.2f%%", (real'(pass_count)/real'(test_count))*100.0);
		
		if (fail_count == 0) begin
			$display("");
			$display("*** ALL TESTS PASSED ***");
		end else begin
			$display("");
			$display("*** TESTS FAILED ***");
		end
		$display("====================================");
		
		$finish;
	end

	// Optional: waveform generation
	initial begin
		$dumpfile("bcd2sevenseg_tb.vcd");
		$dumpvars(0, bcd2sevenseg_tb);
	end

endmodule
