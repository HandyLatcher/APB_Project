class apb_coverage;
    
    mailbox #(apb_transaction) cov_apb_tr_mailbox;

    function new(mailbox #(apb_transaction) cov_apb_tr_mailbox);
        this.cov_apb_tr_mailbox = cov_apb_tr_mailbox;
        apb_cg= new();
    endfunction 
    
    covergroup apb_cg with function sample(logic [31:0] sample_addr, logic sample_write, logic [3:0] sample_strb);

    addr_cp: coverpoint sample_addr {
        bins addr_0x00 = {32'h00};
        bins addr_0x04 = {32'h04};
        bins addr_0x08 = {32'h08};
        bins addr_0x0C = {32'h0C};
    }

    op_strb_cp: coverpoint {sample_write, sample_strb} {
        bins read          = {5'b0_0000};
        bins write_none    = {5'b1_0000};
        bins write_partial = {[5'b1_0001:5'b1_1110]};
        bins write_full    = {5'b1_1111};
    }

    addr_op_strb_cross: cross addr_cp, op_strb_cp;

    endgroup
        
    task run();    
        apb_transaction tr;
        
        forever begin
            cov_apb_tr_mailbox.get(tr);
            apb_cg.sample(tr.addr, tr.write, tr.strb);
        end
    
    endtask

endclass

