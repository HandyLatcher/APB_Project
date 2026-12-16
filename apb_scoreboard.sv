class apb_scoreboard;
    logic [31:0] expected_data[3:0]; // 4 registers of 32 bits each
    int fail_count;
    int pass_count;
    int checked_count;

    virtual apb_if.monitor vif; // cant be driver because we are monitoring the signals from the DUT and not driving them
    mailbox #(apb_transaction) mon_apb_tr_mailbox;

    function new(mailbox #(apb_transaction) mon_apb_tr_mailbox, virtual apb_if.monitor vif);
        this.mon_apb_tr_mailbox = mon_apb_tr_mailbox;
        this.vif = vif;
    endfunction

    task run();
         
        apb_transaction received;
        logic addr_valid;
        int reg_index;

        fork
            begin: check_transactions
                forever begin
                    mon_apb_tr_mailbox.get(received);

                    addr_valid = (received.addr == 32'h00 || received.addr == 32'h04 
                                || received.addr == 32'h08 
                                || received.addr == 32'h0C);

                    if (addr_valid === 1'b1) begin
                        if(received.slverr !== 1'b0) begin
                            fail_count++;
                            $error("Valid address %h: expected slverr=0, got slverr=%b", received.addr, received.slverr);
                        end 
                        else
                        pass_count++;
                    end

                    else if (addr_valid === 1'b0) begin
                        if(received.slverr !== 1'b1) begin
                            fail_count++;
                            $error("Invalid address %h: expected slverr=1, got slverr=%b", received.addr, received.slverr);
                        end 
                        else
                        pass_count++;
                    end
            

                    else begin
                        fail_count++;
                        $error("Address %h is not valid. Expected addresses are 0x00, 0x04, 0x08, or 0x0C", received.addr);
                    end

                    case(received.addr) 
                        32'h00: reg_index = 0;
                        32'h04: reg_index = 1;
                        32'h08: reg_index = 2;
                        32'h0C: reg_index = 3;
                    endcase

                    if(addr_valid === 1'b1 && received.write === 1'b1) begin

                        for(int i = 0; i<4; i++) begin
                            if(received.strb[i])
                                expected_data[reg_index][8*i +: 8] = received.wdata[8*i +: 8];
                        end
                    end

                    if(addr_valid === 1'b1 && received.write === 1'b0) begin    
                        if(received.rdata !== expected_data[reg_index]) begin
                            
                            fail_count++;
                            $error("Read data mismatch at address %h: expected %h, got %h", received.addr, expected_data[reg_index], received.rdata);
                        end 
                        
                        else
                        pass_count++;
                    end

                    checked_count++; // Used so $finish can be stopped after all transactions are checked

                end
            end

            begin: watch_reset
                forever begin
                    @(negedge vif.PRESETn);
                        expected_data[0] = 32'b0;
                        expected_data[1] = 32'b0;
                        expected_data[2] = 32'b0;
                        expected_data[3] = 32'b0;
                end
            end
        join

    endtask

endclass


