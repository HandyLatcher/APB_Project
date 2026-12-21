class apb_env;
    mailbox #(apb_transaction) gen_apb_tr_mailbox;
    mailbox #(apb_transaction) mon_apb_tr_mailbox;
    mailbox #(apb_transaction) cov_apb_tr_mailbox;

    apb_generator gen;
    apb_driver drv;
    apb_monitor mon;
    apb_scoreboard sb;
    apb_coverage cov;

    function new(virtual apb_if.driver drv_vif, virtual apb_if.monitor mon_vif);
        gen_apb_tr_mailbox = new();
        mon_apb_tr_mailbox = new();
        cov_apb_tr_mailbox = new();

        gen = new(gen_apb_tr_mailbox);
        drv = new(drv_vif, gen_apb_tr_mailbox); 
        mon = new(mon_vif, mon_apb_tr_mailbox, cov_apb_tr_mailbox);
        sb = new(mon_apb_tr_mailbox, mon_vif);
        cov = new(cov_apb_tr_mailbox);
    endfunction

    task start();
        drv.init();
        fork
            drv.run();
            mon.run();
            sb.run();
            cov.run();
        join_none
    endtask
endclass
