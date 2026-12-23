`timescale 1ns/1ps
module AES_encryption_3round_tb;
    reg clk,rst,in_valid,key_load;
    reg [127:0] txt,key;
    wire [127:0] cypher_txt;
    wire out_valid,in_ready;
    reg [127:0] plaintext [0:7];
    reg [127:0] expected [0:7];
    integer accepted_at [0:7];
    integer total,passed,failed,protocol_errors,i;

    AES_encryption_3round dut(clk,rst,in_valid,key_load,txt,key,cypher_txt,out_valid,in_ready);

    always #5 clk=~clk;

    task run_group;
        input [127:0] test_key;
        input integer n;
        input integer gaps;
        integer sent,received,cycle;
        reg pending;
        begin
            @(negedge clk);
            key=test_key;
            key_load=1;
            in_valid=0;

            @(negedge clk);
            key_load=0;

            repeat(10) @(negedge clk);

            if(in_ready !== 1'b1) begin
                protocol_errors=protocol_errors+1;
                $display("ERROR: Key expansion or in_ready incorrect");
            end

            sent=0;
            received=0;
            pending=0;

            for(cycle=0;cycle<n*9+20;cycle=cycle+1) begin
                if(sent<n) begin
                    txt=plaintext[sent];

                    if(!gaps || pending || cycle%5>=2)
                        in_valid=1;
                    else
                        in_valid=0;
                end
                else begin
                    in_valid=0;
                    txt=0;
                end

                @(posedge clk);

                pending=in_valid && (in_ready !== 1'b1);

                if(in_valid && in_ready === 1'b1) begin
                    accepted_at[sent]=cycle;
                    sent=sent+1;
                end

                #1;

                if(received<sent && cycle==accepted_at[received]+10) begin
                    total=total+1;

                    $display("------------------------------------------");
                    $display("TEST CASE %0d",total);
                    $display("Key       : %032h",test_key);
                    $display("Plaintext : %032h",plaintext[received]);
                    $display("Expected  : %032h",expected[received]);
                    $display("Received  : %032h",cypher_txt);
                    $display("out_valid : %b",out_valid);

                    if(out_valid === 1'b1 && cypher_txt === expected[received]) begin
                        passed=passed+1;
                        $display("RESULT    : PASS");
                    end
                    else begin
                        failed=failed+1;
                        $display("RESULT    : FAIL");
                    end

                    received=received+1;
                end
                else if(out_valid !== 1'b0) begin
                    protocol_errors=protocol_errors+1;
                    $display("ERROR: Unexpected out_valid at cycle %0d",cycle);
                end

                @(negedge clk);
            end

            if(sent!=n || received!=n) begin
                $display("ERROR: Timeout");
                $display("Expected blocks : %0d",n);
                $display("Accepted blocks : %0d",sent);
                $display("Checked blocks  : %0d",received);
                failed=failed+n-received;
                total=total+n-received;
            end

            in_valid=0;
        end
    endtask

    task run_test;
        input [127:0] test_key,test_txt,expected_txt;
        begin
            plaintext[0]=test_txt;
            expected[0]=expected_txt;
            run_group(test_key,1,0);
        end
    endtask

    initial begin
        clk=0;
        rst=1;
        in_valid=0;
        key_load=0;
        txt=0;
        key=0;
        total=0;
        passed=0;
        failed=0;
        protocol_errors=0;

        repeat(3) @(negedge clk);

        if(out_valid !== 1'b0 || cypher_txt !== 128'b0 || in_ready !== 1'b0) begin
            protocol_errors=protocol_errors+1;
            $display("ERROR: Reset check failed");
        end

        rst=0;

        run_test(
            128'h000102030405060708090a0b0c0d0e0f,
            128'h00112233445566778899aabbccddeeff,
            128'h69c4e0d86a7b0430d8cdb78070b4c55a
        );

        run_test(
            128'h00000000000000000000000000000000,
            128'h00000000000000000000000000000000,
            128'h66e94bd4ef8a2c3b884cfa59ca342b2e
        );

        run_test(
            128'hffffffffffffffffffffffffffffffff,
            128'hffffffffffffffffffffffffffffffff,
            128'hbcbf217cb280cf30b2517052193ab979
        );

        run_test(
            128'hffffffffffffffffffffffffffffffff,
            128'h00000000000000000000000000000000,
            128'ha1f6258c877d5fcd8964484538bfc92c
        );

        run_test(
            128'h00000000000000000000000000000000,
            128'hffffffffffffffffffffffffffffffff,
            128'h3f5b8cc9ea855a0afa7347d23e8d664e
        );

        run_test(
            128'haa55aa55aa55aa55aa55aa55aa55aa55,
            128'h55aa55aa55aa55aa55aa55aa55aa55aa,
            128'h96c400c07871ba3549dba65e26bcbfb2
        );

        plaintext[0]=128'h6bc1bee22e409f96e93d7e117393172a;
        plaintext[1]=128'hae2d8a571e03ac9c9eb76fac45af8e51;
        plaintext[2]=128'h30c81c46a35ce411e5fbc1191a0a52ef;
        plaintext[3]=128'hf69f2445df4f9b17ad2b417be66c3710;

        expected[0]=128'h3ad77bb40d7a3660a89ecaf32466ef97;
        expected[1]=128'hf5d3d58503b9699de785895a96fdbaaf;
        expected[2]=128'h43b1cd7f598ece23881b00e3ed030688;
        expected[3]=128'h7b0c785e27e8ad3f8223207104725dd4;

        for(i=4;i<8;i=i+1) begin
            plaintext[i]=plaintext[7-i];
            expected[i]=expected[7-i];
        end

        $display("CONTINUOUS PIPELINE TEST");
        run_group(128'h2b7e151628aed2a6abf7158809cf4f3c,8,0);

        $display("PIPELINE TEST WITH INPUT GAPS");
        run_group(128'h2b7e151628aed2a6abf7158809cf4f3c,4,1);

        $display("==========================================");
        $display("       AES 3-ROUND TEST SUMMARY");
        $display("==========================================");
        $display("Total test cases : %0d",total);
        $display("Passed           : %0d",passed);
        $display("Failed           : %0d",failed);
        $display("Protocol errors  : %0d",protocol_errors);

        if(failed==0 && protocol_errors==0 && passed==18)
            $display("FINAL RESULT: ALL TESTS PASSED");
        else
            $display("FINAL RESULT: TEST FAILED");

        $display("==========================================");
        $finish;
    end
    integer trace_count;

always @(posedge clk) begin
    trace_count=dut.count;
    #2;
    if(!rst && dut.key_ready && key==128'h000102030405060708090a0b0c0d0e0f) begin
        if(dut.start1)
            $display("R0: %032h",dut.c_txt0);
        if(dut.start2)
            $display("R1 unit: Count=%0d Data=%032h",trace_count,dut.c_txt1);
        if(dut.start3)
            $display("R2 unit: Count=%0d Data=%032h",trace_count,dut.c_txt2);
        if(dut.start4)
            $display("R3 unit: Count=%0d Data=%032h",trace_count,dut.c_txt3);
        if(out_valid)
            $display("R10: %032h",cypher_txt);
    end
end
endmodule