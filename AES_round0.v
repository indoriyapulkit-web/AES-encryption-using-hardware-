module AES_round0(
    input clk,rst,start,
    input [127:0] txt,key,
    output reg [127:0] cypher_txt,
    output reg  done 
    );
    always@(posedge clk ) begin 
        if(rst) begin 
            cypher_txt<=0; 
            done <=0;
        end 
        else begin 
            done <=start;
            if(start) begin 
                cypher_txt<=txt^key;  
            end
        end 
    end 
endmodule
