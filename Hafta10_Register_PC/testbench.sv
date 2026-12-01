`timescale 1ns / 1ps

module tb_program_counter;

    // Testbench sinyalleri
    logic       clk;
    logic       rst;
    logic       en;
    logic       jump_en;
    logic [7:0] jump_addr;
    logic [7:0] pc;

    // Tasarımın (DUT) örneklenmesi
    program_counter dut (
        .clk       (clk),
        .rst       (rst),
        .en        (en),
        .jump_en   (jump_en),
        .jump_addr (jump_addr),
        .pc        (pc)
    );

    // 10 ns periyotlu saat sinyali (her 5 ns'de bir terslenir)
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // EPWave zamanlama diyagramı için VCD kaydı
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_program_counter);
    end

    // Doğrulama senaryosu
    initial begin
        $display("Zaman(ns) | rst | en | jump_en | jump_addr | pc");
        $display("------------------------------------------------");

        // 0 - 12 ns: Başlangıç ve Asenkron Reset
        rst       = 1'b1;
        en        = 1'b0;
        jump_en   = 1'b0;
        jump_addr = 8'd0;
        #1 $display("%8t |  %0b  | %0b  |    %0b    |    %3d    | %3d (Reset)",
                    $time, rst, en, jump_en, jump_addr, pc);

        // 12 ns: Reset kaldırılır, ardışıl sayma başlar (15, 25, 35 ns vuruşları)
        #11; // t = 12 ns
        rst = 1'b0;
        en  = 1'b1;

        // 40 ns: 4. ve 5. saat vuruşlarında (45 ns, 55 ns) duraklatma için en = 0
        #28; // t = 40 ns
        en = 1'b0;

        // 60 ns: 6. saat vuruşunda (65 ns) 20 adresine atlama (Jump -> 20)
        #20; // t = 60 ns
        en        = 1'b1;
        jump_en   = 1'b1;
        jump_addr = 8'd20;

        // 70 ns: 7. ve 8. saat vuruşlarında (75 ns, 85 ns) yeni adresten ardışıl artış
        #10; // t = 70 ns
        jump_en = 1'b0;

        // 90 ns: Simülasyonu sonlandır
        #20; // t = 90 ns
        $finish;
    end

    // Her saat yükselen kenarından hemen sonra güncel çıkışları yazdır
    always @(posedge clk) begin
        $strobe("%8t |  %0b  | %0b  |    %0b    |    %3d    | %3d",
                $time, rst, en, jump_en, jump_addr, pc);
    end

endmodule
