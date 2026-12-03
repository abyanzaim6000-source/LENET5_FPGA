// ---- shared print / check tasks (included inside both testbenches) ----
task print_image;
    integer r, c, v;
    begin
        $display("\n======== INPUT: real MNIST test[0] image, INT8 (28x28) ========");
        for (r = 0; r < 28; r = r + 1) begin
            $write("  ");
            for (c = 0; c < 28; c = c + 1) begin
                v = img[r*28+c];
                if      (v > 80) $write("##");
                else if (v > 20) $write("++");
                else             $write(" .");
            end
            $write("\n");
        end
    end
endtask

task print_and_check;
    integer ch, r, c, i;
    begin
        errors = 0;
        for (ch = 0; ch < 6; ch = ch + 1) begin
            $display("\n---- S2 output channel %0d (14x14, INT8) ----", ch);
            for (r = 0; r < 14; r = r + 1) begin
                for (c = 0; c < 14; c = c + 1) begin
                    i = ch*196 + r*14 + c;
                    $write("%4d", s2[i]);
                    if ((^s2[i] === 1'bx) || (s2[i] !== s2_exp[i])) errors = errors + 1;
                end
                $write("\n");
            end
        end
        fd = $fopen(OUT_FILE, "w");
        for (i = 0; i < 1176; i = i + 1) $fdisplay(fd, "%0d", s2[i]);
        $fclose(fd);
    end
endtask
