module apb_reg_bank (apb_if.dut bus);
    logic [31:0] regs [3:0]; // 4 registers of 32 bits each
    logic addr_valid;
    logic [1:0] reg_index;
    
    always_comb begin
        addr_valid = 1'b1;
        reg_index  = 2'd0;

        case (bus.PADDR)
            32'h00: reg_index = 2'd0;
            32'h04: reg_index = 2'd1;
            32'h08: reg_index = 2'd2;
            32'h0C: reg_index = 2'd3;
            default: addr_valid = 1'b0;
        endcase
    end

    assign bus.PREADY = 1'b1;
    assign bus.PSLVERR = bus.PSEL &&bus.PENABLE && bus.PREADY &&!addr_valid;

    always_comb begin
        bus.PRDATA = 32'd0;

        if (bus.PSEL && !bus.PWRITE && addr_valid)
            bus.PRDATA = regs[reg_index];
    end

    always_ff @(posedge bus.PCLK or negedge bus.PRESETn) begin
        if (!bus.PRESETn) begin
            foreach (regs[i])
                regs[i] <= 32'd0;
        end
        
        else if (bus.PSEL && bus.PENABLE && bus.PREADY && bus.PWRITE && addr_valid)begin
            for (int i = 0; i < 4; i++) begin
                if (bus.PSTRB[i])
                    regs[reg_index][8*i +: 8] <= bus.PWDATA[8*i +: 8];
            end 
        end   
    end
endmodule
