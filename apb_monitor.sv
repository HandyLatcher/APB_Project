class apb_monitor;

    virtual apb_if.monitor vif;
    mailbox #(apb_transaction) mon_apb_tr_mailbox;
    mailbox #(apb_transaction) cov_apb_tr_mailbox;

    function new(virtual apb_if.monitor vif, mailbox #(apb_transaction) mon_apb_tr_mailbox, mailbox #(apb_transaction) cov_apb_tr_mailbox);
        this.vif = vif;
        this.mon_apb_tr_mailbox = mon_apb_tr_mailbox;
        this.cov_apb_tr_mailbox = cov_apb_tr_mailbox;
    endfunction  

    task run();
        forever begin
            @(posedge vif.PCLK);
            
            if (vif.PSEL && vif.PENABLE && vif.PREADY) begin
                
                apb_transaction observed;
                observed = new();
                
                observed.addr   = vif.PADDR;
                observed.write  = vif.PWRITE;
                observed.wdata  = vif.PWDATA;
                observed.strb   = vif.PSTRB;
                observed.rdata  = vif.PRDATA;
                observed.slverr = vif.PSLVERR;
                observed.prot   = vif.PPROT;

                $display("MON: addr=%08h write=%b wdata=%08h strb=%b rdata=%08h slverr=%b",
                observed.addr, observed.write, observed.wdata,
                observed.strb, observed.rdata, observed.slverr);

                mon_apb_tr_mailbox.put(observed);
                cov_apb_tr_mailbox.put(observed);
            end
        end
    endtask
endclass