module tb_top;
    logic PCLK = 0;
    logic PRESETn = 0;

    always #5 PCLK = ~PCLK;

    apb_if intf(.PCLK(PCLK), .PRESETn(PRESETn));
    apb_reg_bank dut(intf);
    apb_assertion assertions(intf);

    // Capture class-driven interface signals for Verilator VCD tracing.
    logic [31:0] trace_PADDR, trace_PWDATA;
    logic [3:0]  trace_PSTRB;
    logic [2:0]  trace_PPROT;
    logic        trace_PSEL, trace_PENABLE, trace_PWRITE;

    always @(negedge PCLK) begin
        #1; // Sample after the driver updates the bus on this edge.
        trace_PADDR   = intf.PADDR;
        trace_PWDATA  = intf.PWDATA;
        trace_PSTRB   = intf.PSTRB;
        trace_PPROT   = intf.PPROT;
        trace_PSEL    = intf.PSEL;
        trace_PENABLE = intf.PENABLE;
        trace_PWRITE  = intf.PWRITE;
    end
    
    apb_env env;
    apb_transaction tr;
    
    initial begin
        $dumpfile("apb_wave.vcd");
        $dumpvars(0, tb_top);

        env = new(intf, intf);
        env.start();
        
        @(negedge PCLK); //negedge used so dut and reset can avoid race, dut might capture reset as 1 or 0 at same posedge
        PRESETn = 1;

        @(negedge PCLK);
        PRESETn = 0;   //scoreboard sees this negedge of PRESETn
        
        @(negedge PCLK);
        PRESETn = 1;

        for(int i = 0; i<4; i++) begin
            tr = new();
            tr.addr  = i*4;
            tr.write = 1'b0;
            tr.wdata = 32'h0;
            tr.strb  = 4'b0000;
            tr.prot  = 3'b000;
            env.gen.gen_apb_tr_mailbox.put(tr);
        end

        for (int addr_index = 0; addr_index < 4; addr_index++) begin
            
            for(int mask = 0; mask < 16; mask++) begin
                
                tr       = new();
                tr.addr  = addr_index * 4;
                tr.write = 1'b1;
                tr.wdata = 32'hAABBCCDD;
                tr.strb  = 4'b1111;
                tr.prot  = 3'b000;
                env.gen.gen_apb_tr_mailbox.put(tr);
                
                tr       = new();
                tr.addr  = addr_index * 4;
                tr.write = 1'b1;
                tr.wdata = 32'h11223344;
                tr.strb  = mask[3:0];
                tr.prot  = 3'b000;
                env.gen.gen_apb_tr_mailbox.put(tr);

                tr       = new();
                tr.addr  = addr_index * 4;
                tr.write = 1'b0;
                tr.wdata = 32'h0;
                tr.strb  = 4'b0000;
                tr.prot  = 3'b000;
                env.gen.gen_apb_tr_mailbox.put(tr);
            end
        end

        for (int i = 0; i < 4; i++) begin
            tr       = new();
            tr.addr  = i * 4;
            tr.write = 1'b1;
            tr.wdata = i + 1;      
            tr.strb  = 4'b1111;
            tr.prot  = 3'b000;
            env.gen.gen_apb_tr_mailbox.put(tr);
        end

        for (int i = 0; i < 4; i++) begin
            tr       = new();
            tr.addr  = i * 4;
            tr.write = 1'b0;
            tr.wdata = 32'h0;
            tr.strb  = 4'b0000;
            tr.prot  = 3'b000;
            env.gen.gen_apb_tr_mailbox.put(tr);
        end

        tr      = new();
        tr.addr  = 32'h0;
        tr.write = 1'b1;
        tr.wdata = 32'h00000000;
        tr.strb  = 4'b1111;
        tr.prot  = 3'b000;
        env.gen.gen_apb_tr_mailbox.put(tr);

        tr      = new();
        tr.addr  = 32'h4;
        tr.write = 1'b1;
        tr.wdata = 32'hFFFFFFFF;
        tr.strb  = 4'b1111;
        tr.prot  = 3'b000;
        env.gen.gen_apb_tr_mailbox.put(tr);

        tr       = new();
        tr.addr  = 32'h0;
        tr.write = 1'b0;
        tr.wdata = 32'h00000000;
        tr.strb  = 4'b0000;
        tr.prot  = 3'b000;
        env.gen.gen_apb_tr_mailbox.put(tr);

        tr       = new();
        tr.addr  = 32'h4;
        tr.write = 1'b0;
        tr.wdata = 32'h00000000;
        tr.strb  = 4'b0000;
        tr.prot  = 3'b000;
        env.gen.gen_apb_tr_mailbox.put(tr);

        tr       = new();
        tr.addr  = 32'h10;
        tr.write = 1'b1;
        tr.wdata = 32'hAABBCCDD;
        tr.strb  = 4'b1111;
        tr.prot  = 3'b000;
        env.gen.gen_apb_tr_mailbox.put(tr);

        tr       = new();
        tr.addr  = 32'h10;
        tr.write = 1'b0;
        tr.wdata = 32'hAABBCCDD;
        tr.strb  = 4'b0000;
        tr.prot  = 3'b000;
        env.gen.gen_apb_tr_mailbox.put(tr);

        for (int i = 0; i < 4; i++) begin
            tr = new();
            tr.addr  = i * 4;
            tr.write = 1'b0;
            tr.wdata = 32'h0;
            tr.strb  = 4'b0000;
            tr.prot  = 3'b000;
            env.gen.gen_apb_tr_mailbox.put(tr);
        end
        
        wait (env != null && env.sb != null && env.sb.checked_count == 214);    

        $finish;
    end

endmodule
