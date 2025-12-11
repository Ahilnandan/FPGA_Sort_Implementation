module top_module #(
    parameter NUM_VALS = 5,
    parameter DATA_WIDTH = 16,
    parameter ADDR_WIDTH = 4  // Enough to address NUM_VALS locations (2^ADDR_WIDTH >= NUM_VALS)
)(
    input wire clk,
    input wire rst_n,
    output wire uart_tx_serial // expose UART TX line as output
);

    wire [NUM_VALS*DATA_WIDTH-1:0] out;
    wire [NUM_VALS*DATA_WIDTH-1:0] in;
    wire done_sorting;

    // BRAM interface signals
    wire [ADDR_WIDTH-1:0] bram_addr;
    wire [DATA_WIDTH-1:0] bram_din;
    wire [DATA_WIDTH-1:0] bram_dout;
    wire bram_we;
    wire bram_en;

    // Control signals for bubble_sort
    wire [NUM_VALS*DATA_WIDTH-1:0] sorter_in;
    wire [NUM_VALS*DATA_WIDTH-1:0] sorter_out;
    wire sorter_start;
    wire sorter_done;

    wire uart_tx_start;
    reg uart_tx_start_reg;
    reg [7:0] uart_tx_byte;
    wire uart_tx_active;
    wire uart_tx_done;

    // State machine to send all bytes from sorter_out over UART
    reg [3:0] byte_index;
    reg sending;

    reg done_sorting_prev = 0;
    reg transmission_triggered = 0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            uart_tx_start_reg <= 0;
            byte_index <= 0;
            sending <= 0;
            uart_tx_byte <= 0;
            done_sorting_prev <= 0;
            transmission_triggered <= 0;
        end else begin
            done_sorting_prev <= done_sorting;
            
            // Detect rising edge of done_sorting
            if (done_sorting && !done_sorting_prev && !transmission_triggered) begin
                sending <= 1;
                byte_index <= 0;
                uart_tx_start_reg <= 1;
                transmission_triggered <= 1;
                uart_tx_byte <= sorter_out[NUM_VALS*DATA_WIDTH-1 -: 8];
            end else if (sending) begin
                uart_tx_start_reg <= 0;

                if (uart_tx_done) begin
                    if (byte_index < NUM_VALS*DATA_WIDTH/8 - 1) begin
                        byte_index <= byte_index + 1;
                        uart_tx_byte <= sorter_out[NUM_VALS*DATA_WIDTH-1-(byte_index+1)*8 -: 8];
                        uart_tx_start_reg <= 1;
                    end else begin
                        sending <= 0;
                        transmission_triggered <= 0;  // Reset for next done_sorting pulse
                    end
                end
            end else begin
                uart_tx_start_reg <= 0;
            end
        end
    end


    uart_tx #(
        .CLKS_PER_BIT(868)  // For 100 MHz clock and 115200 baud
    ) uart_transmitter (
        .i_clk(clk),
        .i_tx_dv(uart_tx_start_reg),
        .i_tx_byte(uart_tx_byte),
        .o_tx_active(uart_tx_active),
        .o_tx_serial(uart_tx_serial),
        .o_tx_done(uart_tx_done)
    );


    // Instantiate BRAM (Block Memory Generator, Simple Dual Port RAM)
    bubble_bram bram (
        .clka(clk),
        .ena(bram_en),
        .wea(bram_we),
        .addra(bram_addr),
        .dina(bram_din),
        .douta(bram_dout)
    );

    bubble_sort #(
        .NUM_VALS(NUM_VALS),
        .SIZE(DATA_WIDTH)
    ) sorter_inst (
        .clk(clk),
        .in(sorter_in),
        .out(sorter_out)
    );

    controller #(
        .NUM_VALS(NUM_VALS),
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) ctrl_inst (
        .clk(clk),
        .rst_n(rst_n),
        .done(done_sorting),

        // BRAM interface signals
        .bram_addr(bram_addr),
        .bram_din(bram_din),
        .bram_dout(bram_dout),
        .bram_we(bram_we),
        .bram_en(bram_en),

        // Bubble sort interface
        .sorter_in(sorter_in),
        .sorter_out(sorter_out)
    );
    

endmodule
