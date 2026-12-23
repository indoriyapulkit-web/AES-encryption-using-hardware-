module AES_key_expansion(
    input clk, rst,start,
    input [127:0]key,
    output reg ready,
    output reg [127:0]key0,
    output [127:0]key1, key2,key3, key4,key5,key6 ,key7 ,key8,key9,key10
    );
    wire start2,start3,start4,start5,start6,start7,start8,start9,start10,done;
    
    AES_key_g k1(clk ,rst,start,key,8'h01,key1,start2);
    AES_key_g k2(clk ,rst,start2,key1,8'h02,key2,start3);
    AES_key_g k3(clk ,rst,start3,key2,8'h04,key3,start4);
    AES_key_g k4(clk ,rst,start4,key3,8'h08,key4,start5);
    AES_key_g k5(clk ,rst,start5,key4,8'h10,key5,start6);
    AES_key_g k6(clk ,rst,start6,key5,8'h20,key6,start7);
    AES_key_g k7(clk ,rst,start7,key6,8'h40,key7,start8);
    AES_key_g k8(clk ,rst,start8,key7,8'h80,key8,start9);
    AES_key_g k9(clk ,rst,start9,key8,8'h1b,key9,start10);
    AES_key_g k10(clk ,rst,start10,key9,8'h36,key10,done);

    always@(posedge clk) begin 
        if(rst) begin
            ready<=0;
            key0<=0;
        end
        else begin
            if(start) begin
                key0<=key;
                ready<=0;
             end
            else if(done) ready<=1;
        end 
    end
endmodule
