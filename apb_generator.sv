class apb_generator;

    mailbox #(apb_transaction) gen_apb_tr_mailbox;

    function new(mailbox#(apb_transaction) gen_apb_tr_mailbox);
        this.gen_apb_tr_mailbox = gen_apb_tr_mailbox;
    endfunction

    task run(int count);
        apb_transaction tr;

        repeat(count) begin
            tr = new();

            if(tr.randomize()== 0)
                $fatal(1, "Randomization failed for apb_transaction");
                            
            gen_apb_tr_mailbox.put(tr);
        end
    endtask
endclass
        