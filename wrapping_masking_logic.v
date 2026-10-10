module ptr_mask_wrap (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       inc,            // wr_fire or rd_fire
    input  wire [2:0] active_bits,    // 3,4,5,6
    output reg  [5:0] ptr,
    output reg        wrap
);
    reg  [5:0] mask;
    wire [5:0] ptr_inc = ptr + 1'b1;
    integer i;

    // Logic 1: masking (3 bits -> 000111, 4 bits -> 001111, ...)
    always @(*) begin
        mask = 6'b111111 >> (6 - active_bits);
    end

    // Logic 2: overflow / wrap, applied only to bits inside the mask
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ptr  <= 6'b0;
            wrap <= 1'b0;
        end else if (inc) begin
            for (i = 0; i < 6; i = i + 1) begin
                if (mask[i])                        // bit is live
                    ptr[i] <= (ptr == mask) ? 1'b0  // at top: clear to 0
                                            : ptr_inc[i];
                // else: bit is gated off, so it holds its value (stays 0)
            end
            if (ptr == mask)
                wrap <= ~wrap;                      // toggle wrap bit for full/empty
        end
    end
endmodule
