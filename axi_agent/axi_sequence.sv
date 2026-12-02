```systemverilog
//------------------------ BASE AXI SEQUENCE -------------------------------//

class axi_sequence extends uvm_sequence #(axi_xtn);

    `uvm_object_utils(axi_sequence)

    function new(string name = "axi_sequence");
        super.new(name);
    endfunction

endclass


//------------------------ 1) FIXED WRITE SEQUENCE -------------------------//

class axi_fixed_write_sequence extends axi_sequence;

    `uvm_object_utils(axi_fixed_write_sequence)

    function new(string name = "axi_fixed_write_sequence");
        super.new(name);
    endfunction

    task body();

        repeat(1)
        begin
            req = axi_xtn::type_id::create("req");

            start_item(req);

            if(!req.randomize() with {
                awburst == 2'd0;
                awvalid == 1;
                arvalid == 0;
                awlen == 5;
            })
                `uvm_fatal("RAND", "Fixed Write Randomization Failed")

            finish_item(req);
        end

    endtask

endclass


//------------------------ 2) FIXED READ SEQUENCE --------------------------//

class axi_fixed_read_sequence extends axi_sequence;

    `uvm_object_utils(axi_fixed_read_sequence)

    function new(string name = "axi_fixed_read_sequence");
        super.new(name);
    endfunction

    task body();

        $display("FIXED READ SEQUENCE STARTED");

        repeat(1)
        begin
            req = axi_xtn::type_id::create("req");

            start_item(req);

            if(!req.randomize() with {
                arburst == 2'd0;
                awvalid == 0;
                arvalid == 1;
                arlen == 5;
            })
                `uvm_fatal("RAND", "Fixed Read Randomization Failed")

            finish_item(req);
        end

    endtask

endclass


//------------------------ 3) INCREMENT WRITE SEQUENCE --------------------//

class axi_increment_write_sequence extends axi_sequence;

    `uvm_object_utils(axi_increment_write_sequence)

    function new(string name = "axi_increment_write_sequence");
        super.new(name);
    endfunction

    task body();

        repeat(1)
        begin
            req = axi_xtn::type_id::create("req");

            start_item(req);

            if(!req.randomize() with {
                awburst == 2'd1;
                awvalid == 1;
                arvalid == 0;
                awlen == 5;
            })
                `uvm_fatal("RAND", "Increment Write Randomization Failed")

            finish_item(req);
        end

    endtask

endclass


//------------------------ 4) INCREMENT READ SEQUENCE ----------------------//

class axi_increment_read_sequence extends axi_sequence;

    `uvm_object_utils(axi_increment_read_sequence)

    function new(string name = "axi_increment_read_sequence");
        super.new(name);
    endfunction

    task body();

        repeat(1)
        begin
            req = axi_xtn::type_id::create("req");

            start_item(req);

            if(!req.randomize() with {
                arburst == 2'd1;
                awvalid == 0;
                arvalid == 1;
                arlen == 5;
            })
                `uvm_fatal("RAND", "Increment Read Randomization Failed")

            finish_item(req);
        end

    endtask

endclass


//------------------------ 5) WRAP WRITE SEQUENCE -------------------------//

class axi_wrap_write_sequence extends axi_sequence;

    `uvm_object_utils(axi_wrap_write_sequence)

    function new(string name = "axi_wrap_write_sequence");
        super.new(name);
    endfunction

    task body();

        repeat(1)
        begin
            req = axi_xtn::type_id::create("req");

            start_item(req);

            if(!req.randomize() with {
                awburst == 2'd2;
                awvalid == 1;
                arvalid == 0;
                awlen == 5;
            })
                `uvm_fatal("RAND", "Wrap Write Randomization Failed")

            finish_item(req);
        end

    endtask

endclass


//------------------------ 6) WRAP READ SEQUENCE ---------------------------//

class axi_wrap_read_sequence extends axi_sequence;

    `uvm_object_utils(axi_wrap_read_sequence)

    function new(string name = "axi_wrap_read_sequence");
        super.new(name);
    endfunction

    task body();

        repeat(1)
        begin
            req = axi_xtn::type_id::create("req");

            start_item(req);

            if(!req.randomize() with {
                arburst == 2'd2;
                awvalid == 0;
                arvalid == 1;
                arlen == 5;
            })
                `uvm_fatal("RAND", "Wrap Read Randomization Failed")

            finish_item(req);
        end

    endtask

endclass
```
