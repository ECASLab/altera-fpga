// 10-bit binary (0..1023) to 4-digit BCD converter (double-dabble, combinational, no loops)
module bin2bcd (
    input  logic [9:0] bin,
    output logic [3:0] thousands,
    output logic [3:0] hundreds,
    output logic [3:0] tens,
    output logic [3:0] ones
);

    // Add 3 to each BCD digit that is >= 5
    function automatic logic [3:0] fix(input logic [3:0] d);
        return (d >= 4'd5) ? d + 4'd3 : d;
    endfunction

    // One double-dabble step on {thousands, hundreds, tens, ones, bin}
    function automatic logic [25:0] step(input logic [25:0] s);
        logic [25:0] t;
        t = {fix(s[25:22]), fix(s[21:18]), fix(s[17:14]), fix(s[13:10]), s[9:0]};
        return t << 1;
    endfunction

    logic [25:0] s0, s1, s2, s3, s4, s5, s6, s7, s8, s9, s10;

    always_comb begin
        s0  = {16'd0, bin};
        s1  = step(s0);
        s2  = step(s1);
        s3  = step(s2);
        s4  = step(s3);
        s5  = step(s4);
        s6  = step(s5);
        s7  = step(s6);
        s8  = step(s7);
        s9  = step(s8);
        s10 = step(s9);

        ones      = s10[13:10];
        tens      = s10[17:14];
        hundreds  = s10[21:18];
        thousands = s10[25:22];
    end

endmodule
