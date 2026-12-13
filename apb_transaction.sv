class apb_transaction; //Transaction structure is our design choice; APB protocol behavior is governed by the specification.
    
    rand logic [31:0] addr; // That's why not all signals are written in transaction
    rand logic        write;
    rand logic [31:0] wdata;
    rand logic [3:0]  strb;
    rand logic [2:0]  prot;
    logic      [31:0] rdata;
    logic           slverr;

    constraint addr_c {addr inside {[32'h00,32'h04,32'h08,32'h0C]};} // Constraint to limit the address range to 0x00 to 0x0C
    
    constraint strb_c {strb inside {[4'b0000, 4'b0001, 4'b0010, 4'b0100, 4'b1000, 4'b1111]};
                        
                        if (write == 1'b0)
                            strb == 4'b0000;            
                       } // Constraint to limit the strobe values to valid options

    
endclass
