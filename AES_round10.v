module AES_round10(
    input clk ,rst ,start ,
    input [127:0] key ,txt,
    output reg [127:0] cypher_txt,
    output reg done 
    );
    wire [127:0] sub_txt; 
    reg [127:0] c_txt;
    AES_key_sbox s0  (txt[7:0],     sub_txt[7:0]);
    AES_key_sbox s1  (txt[15:8],    sub_txt[15:8]);
    AES_key_sbox s2  (txt[23:16],   sub_txt[23:16]);
    AES_key_sbox s3  (txt[31:24],   sub_txt[31:24]);
    
    AES_key_sbox s4  (txt[39:32],   sub_txt[39:32]);
    AES_key_sbox s5  (txt[47:40],   sub_txt[47:40]);
    AES_key_sbox s6  (txt[55:48],   sub_txt[55:48]);
    AES_key_sbox s7  (txt[63:56],   sub_txt[63:56]);
    
    AES_key_sbox s8  (txt[71:64],   sub_txt[71:64]);
    AES_key_sbox s9  (txt[79:72],   sub_txt[79:72]);
    AES_key_sbox s10 (txt[87:80],   sub_txt[87:80]);
    AES_key_sbox s11 (txt[95:88],   sub_txt[95:88]);
    
    AES_key_sbox s12 (txt[103:96],  sub_txt[103:96]);
    AES_key_sbox s13 (txt[111:104], sub_txt[111:104]);
    AES_key_sbox s14 (txt[119:112], sub_txt[119:112]);
    AES_key_sbox s15 (txt[127:120], sub_txt[127:120]);
    always@(*) begin 
      c_txt[127:96]={sub_txt[127:120],sub_txt[87:80],sub_txt[47:40],sub_txt[7:0]};
      c_txt[95:64]={sub_txt[95:88],sub_txt[55:48],sub_txt[15:8],sub_txt[103:96]};
      c_txt[63:32]={sub_txt[63:56],sub_txt[23:16],sub_txt[111:104],sub_txt[71:64]};
      c_txt[31:0]={sub_txt[31:24],sub_txt[119:112],sub_txt[79:72],sub_txt[39:32]};
      c_txt=c_txt^key;
    end 
    always@(posedge clk) begin 
        if(rst) begin
            cypher_txt<=0;
            done <=0;
        end 
        else begin 
            done <=start;
            if(start) begin 
                cypher_txt<=c_txt;
            end
        end 
    end
endmodule
