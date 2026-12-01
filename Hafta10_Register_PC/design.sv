// Görev A: 8-Bit Register Modülü
module register_8bit (
    input  logic       clk,   // Saat sinyali
    input  logic       rst,   // Asenkron sıfırlama (1 ise anında sıfırlar)
    input  logic       en,    // Yazma yetkisi (1 ise yeni veri yazılır)
    input  logic [7:0] d,     // 8-bit veri girişi
    output logic [7:0] q      // Saklanan 8-bit çıkış
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            q <= 8'd0;        // Asenkron reset: saat beklenmeden sıfırlanır
        else if (en)
            q <= d;           // Saat yükselen kenarında yeni veri yazılır
        // en == 0 ise mevcut q değeri korunur
    end

endmodule


// Görev B: Program Sayacı Modülü
module program_counter (
    input  logic       clk,       // Saat sinyali
    input  logic       rst,       // Asenkron sıfırlama
    input  logic       en,        // Sayma / yazma yetkisi
    input  logic       jump_en,   // Dallanma (atlama) kontrol sinyali
    input  logic [7:0] jump_addr, // Atlama hedef adresi
    output logic [7:0] pc         // Mevcut program sayacı değeri
);

    logic [7:0] pc_next;

    // 2:1 MUX ve +1 Toplayıcı (Kombinasyonel sonraki adres mantığı)
    assign pc_next = jump_en ? jump_addr : (pc + 8'd1);

    // 8-bit Register modülünün örneklenmesi (Instantiation)
    register_8bit u_pc_reg (
        .clk (clk),
        .rst (rst),
        .en  (en),
        .d   (pc_next),
        .q   (pc)
    );

endmodule
