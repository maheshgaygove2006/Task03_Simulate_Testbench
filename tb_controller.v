`timescale 1ns/1ns
// Self-checking testbench. Options: +FILE=<csv>  +VCD
module tb_controller;
    reg clk = 0, reset = 1, enable = 0, input_a = 0, input_b = 0;
    wire y;
    reg [1023:0] line, file;
    reg [127:0] id;
    reg [7:0] c;
    reg [7:0] val [1:5];
    integer len [1:5];
    integer fd, n, i, f, row = 1, rows = 0, fails = 0, rejected = 0, tfails = 0;
    reg bad;

    controller dut (.clk(clk), .reset(reset), .enable(enable),
                    .input_a(input_a), .input_b(input_b), .y(y));
    always #5 clk = ~clk;

    // Split one CSV line into case_id and five one-bit fields
    task parse;
        begin
            id = 0; f = 0;
            for (i = 1; i <= 5; i = i + 1) begin len[i] = 0; val[i] = 0; end
            for (i = 0; i < n; i = i + 1) begin
                c = line[8*(n-i)-1 -: 8];
                if (c == ",") f = f + 1;
                else if (c != 8'h0a && c != 8'h0d) begin
                    if (f == 0) id = {id[119:0], c};
                    else if (f <= 5) begin len[f] = len[f] + 1; val[f] = c; end
                end
            end
            bad = (f != 5);
            for (i = 1; i <= 5; i = i + 1)
                if (len[i] != 1 || (val[i] != "0" && val[i] != "1")) bad = 1;
        end
    endtask

    task check(input exp, input [255:0] label);
        begin
            if (y !== exp) tfails = tfails + 1;
            $display("TIMING %0s expected=%b observed=%b %s", label, exp, y,
                     (y === exp) ? "PASS" : "FAIL");
        end
    endtask

    initial begin
        if (!$value$plusargs("FILE=%s", file)) file = "input/practice-data.csv";
        if ($test$plusargs("VCD")) begin
            $dumpfile("output/waveform.vcd");
            $dumpvars(0, tb_controller);
        end
        fd = $fopen(file, "r");
        if (fd == 0) begin $display("ERROR cannot open input"); $finish; end
        n = $fgets(line, fd);                       // header
        n = $fgets(line, fd);
        while (n > 0) begin
            row = row + 1;
            parse;
            if (bad) begin
                rejected = rejected + 1;
                $display("REJECT line %0d %0s: missing or non 0/1 field", row, id);
            end else begin
                @(negedge clk);
                reset = val[1][0]; enable = val[2][0];
                input_a = val[3][0]; input_b = val[4][0];
                @(posedge clk); #1;
                rows = rows + 1;
                if (y !== val[5][0]) fails = fails + 1;
                $display("%0s reset=%b enable=%b a=%b b=%b expected=%b observed=%b %s",
                         id, reset, enable, input_a, input_b, val[5][0], y,
                         (y === val[5][0]) ? "PASS" : "FAIL");
            end
            n = $fgets(line, fd);
        end
        $display("SUMMARY rows=%0d fails=%0d rejected=%0d", rows, fails, rejected);

        // Reset must take effect only at a rising clock edge
        @(negedge clk); reset = 0; enable = 1; input_a = 1; input_b = 1;
        @(posedge clk); #1; check(1'b1, "set");
        @(negedge clk); reset = 1;
        #1; check(1'b1, "reset_before_edge");
        @(posedge clk); #1; check(1'b0, "reset_after_edge");
        $display("TIMING_SUMMARY fails=%0d", tfails);
        $finish;
    end
endmodule
