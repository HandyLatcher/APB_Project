module apb_assertion (apb_if.monitor bus);

    property p_setup_to_access;
        @(posedge bus.PCLK) disable iff (!bus.PRESETn)
        (bus.PSEL && !bus.PENABLE) |=> (bus.PSEL && bus.PENABLE);
        endproperty

    assert property (p_setup_to_access) else $error("Setup to access violation");
    

    property p_access_to_idle;
        @(posedge bus.PCLK) disable iff (!bus.PRESETn)
        (bus.PSEL && bus.PENABLE && bus.PREADY) |=> (!bus.PENABLE);
        endproperty

    assert property (p_access_to_idle) else $error("Access to idle violation");

    property p_stable_signals;
        @(posedge bus.PCLK) disable iff (!bus.PRESETn)
        (bus.PSEL && !bus.PENABLE) |=> (bus.PSEL && bus.PENABLE && $stable({bus.PADDR, bus.PWRITE, bus.PSTRB, bus.PPROT}) && (!bus.PWRITE || $stable(bus.PWDATA))); 
        endproperty
    assert property (p_stable_signals) else $error("Stable signals violation");

    property p_stable_pstrb;
        @(posedge bus.PCLK) disable iff (!bus.PRESETn)
        (bus.PSEL && !bus.PWRITE) |-> (bus.PSTRB == 4'b0000);
        endproperty
    assert property (p_stable_pstrb) else $error("Stable PSTRB violation");


endmodule


