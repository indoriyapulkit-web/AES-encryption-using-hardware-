module AES_encryption_3round(
    input clk ,rst ,in_valid,key_load,
    input [127:0] txt,key,
    output [127:0] cypher_txt,
    output out_valid,in_ready
    );
    reg [3:0]count;
    wire key_ready,start1,start2,start3,start4;
    
    wire [127:0]key0,key1, key2,key3, key4,key5,key6 ,key7 ,key8,key9,key10;
   
    wire [127:0] c_txt0,c_txt1,c_txt2,c_txt3;
    
    AES_key_expansion k1(clk,rst,key_load,key,key_ready,key0,key1, key2,key3, key4,key5,key6 ,key7 ,key8,key9,key10);
    
    AES_round0 r0(clk,rst,in_valid&&in_ready,txt,key0,c_txt0,start1);
    wire [127:0]c_txt_r0;
    assign c_txt_r0=(start1)?c_txt0:c_txt3;
    wire [127:0] keyy1,keyy2,keyy3;
    assign keyy1=(count>=1 && count<=3)?key1:((count>=4 && count<=6)?key4:key7);
    assign keyy2=(count>=2 && count<=4)?key2:((count>=5 && count<=7)?key5:key8);
    assign keyy3=(count>=3 && count<=5)?key3:((count>=6 && count<=8)?key6:key9);
    AES_round r1(clk,(count>=1 && count<=3)?start1:start4,rst,keyy1,c_txt_r0,c_txt1,start2);
    AES_round r2(clk,start2,rst,keyy2,c_txt1,c_txt2,start3);
    AES_round r3(clk,start3,rst,keyy3,c_txt2,c_txt3,start4);
    
    AES_round10 r10(clk,rst,start4&&(count>=1 && count<=3),key10,c_txt3,cypher_txt,out_valid);
    
    assign in_ready=(count<=2)&&key_ready&&!key_load&&!rst;
    
    always @(posedge clk or posedge rst) begin
        if(rst)
            count<=0;
        else if(!key_ready || key_load)
            count<=0;
        else if(count==8)
            count<=0;
        else
            count<=count+1;
    end
endmodule 