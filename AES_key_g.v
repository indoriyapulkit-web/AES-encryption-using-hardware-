module AES_key_g(
    input clk ,rst,start,
    input [127:0] key_in,
    input [7:0] roundc,
    output reg [127:0] key_out,
    output reg done 
    );
    wire [31:0]w_out;
    wire [31:0] sub;
    AES_key_sbox k1(key_in[31:24],sub[7:0]);
    AES_key_sbox k2(key_in[7:0],sub[15:8]);
    AES_key_sbox k3(key_in[15:8],sub[23:16]);
    AES_key_sbox k4(key_in[23:16],sub[31:24]);
    assign w_out=sub^{roundc,24'b0};
    always@(posedge clk ) begin 
        if(rst) begin 
            done<=0;
            key_out<=0;
        end
        else begin 
            done<=start;
            if(start) begin 
                key_out[127:96]<=key_in[127:96]^w_out;
                key_out[95:64]<=key_in[95:64]^(key_in[127:96]^w_out);
                key_out[63:32]<=key_in[63:32]^(key_in[95:64]^(key_in[127:96]^w_out));
                key_out[31:0]<=key_in[31:0]^(key_in[63:32]^(key_in[95:64]^(key_in[127:96]^w_out)));
            end
        end 
    end
endmodule
