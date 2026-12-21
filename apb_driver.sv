class apb_driver; 

    virtual apb_if.driver vif;
    mailbox #(apb_transaction) gen_apb_tr_mailbox;

    function new(virtual apb_if.driver vif, mailbox #(apb_transaction) gen_apb_tr_mailbox);
        this.vif = vif;
        this.gen_apb_tr_mailbox = gen_apb_tr_mailbox;
    endfunction 

    // First task for idle state
    task init();

        vif.PSEL    = 1'b0;
        vif.PENABLE = 1'b0;
        vif.PADDR   = 32'b0;    
        vif.PWRITE  = 1'b0;
        vif.PWDATA  = 32'b0;
        vif.PSTRB   = 4'b0;
        vif.PPROT   = 3'b0;

    endtask

    // Second task for setup and access

    task drive(apb_transaction tr);
       
        @(negedge vif.PCLK);    //setup phase 
        vif.PADDR    = tr.addr;
        vif.PWRITE   = tr.write;
        vif.PWDATA   = tr.wdata;
        vif.PSTRB    = tr.strb; //just like masking, in register u don't want to write all the bytes, so you can mask it with strb
        vif.PSEL     = 1;       
        vif.PENABLE  = 0;
        vif.PPROT    = tr.prot;

        @(negedge vif.PCLK); //Access phase, negative edge of clock is taken so that the slave can sample the address and data at next positive edge
        vif.PENABLE = 1;
        
        do begin //makes sure that at least one rising edge occurs
            @(posedge vif.PCLK); //posedge used to synchronize the driver with the DUT's transfer completion
        end while(!vif.PREADY);
                                                                    
        @(negedge vif.PCLK);    //set idle state again
        vif.PSEL    = 0;
        vif.PENABLE = 0;
   
    endtask 

    task run();
        
        apb_transaction tr;
        forever begin
            gen_apb_tr_mailbox.get(tr);
            drive(tr);
        end
    
    endtask
endclass