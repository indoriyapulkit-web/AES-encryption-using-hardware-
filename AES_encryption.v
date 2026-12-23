module AES_encryption(
    input clk ,rst ,in_valid,key_load,
    input [127:0] txt,key,
    output [127:0] cypher_txt,
    output  out_valid
    );
    wire key_ready,start1,start2,start3,start4,start5,start6,start7,start8,start9,start10;
    wire [127:0]key0,key1, key2,key3, key4,key5,key6 ,key7 ,key8,key9,key10;
   
    wire [127:0] c_txt0,c_txt1,c_txt2,c_txt3,c_txt4,c_txt5,c_txt6,c_txt7,c_txt8,c_txt9,c_txt10;
   
    AES_key_expansion k1(clk,rst,key_load,key,key_ready,key0,key1, key2,key3, key4,key5,key6 ,key7 ,key8,key9,key10);
    
    AES_round0 r0(clk,rst,in_valid&&key_ready,txt,key0 ,c_txt0,start1);
    AES_round r1(clk,start1,rst,key1,c_txt0,c_txt1,start2);
    AES_round r2(clk,start2,rst,key2,c_txt1,c_txt2,start3);
    AES_round r3(clk,start3,rst,key3,c_txt2,c_txt3,start4);
    AES_round r4(clk,start4,rst,key4,c_txt3,c_txt4,start5);
    AES_round r5(clk,start5,rst,key5,c_txt4,c_txt5,start6);
    AES_round r6(clk,start6,rst,key6,c_txt5,c_txt6,start7);
    AES_round r7(clk,start7,rst,key7,c_txt6,c_txt7,start8);
    AES_round r8(clk,start8,rst,key8,c_txt7,c_txt8,start9);
    AES_round r9(clk,start9,rst,key9,c_txt8,c_txt9,start10);
    AES_round10 r10(clk,rst,start10,key10,c_txt9,cypher_txt,out_valid);
    
endmodule
