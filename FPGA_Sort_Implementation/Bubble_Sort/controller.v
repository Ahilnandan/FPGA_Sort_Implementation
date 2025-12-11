module controller #(
    parameter NUM_VALS = 10,
    parameter DATA_WIDTH = 16,
    parameter ADDR_WIDTH = 4
)(
    input wire clk,
    input wire rst_n,
    output reg done,

    // BRAM interface
    output reg [ADDR_WIDTH-1:0] bram_addr,
    output reg [DATA_WIDTH-1:0] bram_din,
    input wire [DATA_WIDTH-1:0] bram_dout,
    output reg bram_we,
    output reg bram_en,

    // Bubble sort interface
    output reg [NUM_VALS*DATA_WIDTH-1:0] sorter_in,
    input wire [NUM_VALS*DATA_WIDTH-1:0] sorter_out
);

    // State encoding without typedef
    localparam IDLE = 2'd0,
               READ_BRAM = 2'd1,
               WAIT_SORT = 2'd2,
               DONE_STATE = 2'd3;

    localparam BRAM_READ_WAIT = 2;

    reg [2:0] current_state, next_state;

    reg [ADDR_WIDTH-1:0] index, waiting;  // for addressing BRAM
    integer i;

    // Internal data array
    reg [DATA_WIDTH-1:0] data_array [0:NUM_VALS-1];

    // FSM sequential logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_state <= IDLE;
            done <= 0;
            bram_en <= 0;
            bram_we <= 0;
            bram_addr <= 0;
            bram_din <= 0;
            index <= 0;
            waiting <= 0;
        end else begin
            current_state <= next_state;

            case (current_state)
                IDLE: begin
                    done <= 0;
                    index <= 0;
                    bram_en <= 1;
                    bram_we <= 0;
                    bram_addr <= waiting;
                    waiting <= waiting + 1; 

                end

                READ_BRAM: begin
                    bram_en <= 1;
                    bram_we <= 0;  // read mode
                    bram_addr <= bram_addr + 1;
                    sorter_in[index*DATA_WIDTH +: DATA_WIDTH] <= bram_dout;

                    if (index < NUM_VALS - 1)
                        index <= index + 1;
                end

                WAIT_SORT: begin
                    bram_en <= 0;
                    bram_we <= 0;
                    // pack data array into sorter_in vector
                    // for (i = 0; i < NUM_VALS; i = i + 1)
                    //     sorter_in[i*DATA_WIDTH +: DATA_WIDTH] <= data_array[i];
                end

                DONE_STATE: begin
                    bram_en <= 0;
                    bram_we <= 0;
                    done <= 1;
                end
            endcase
        end
    end

    // Next state logic
    always @(*) begin
        case (current_state)
            IDLE: next_state = (waiting == BRAM_READ_WAIT) ? READ_BRAM : IDLE;
            READ_BRAM: next_state = (index == NUM_VALS - 1) ? WAIT_SORT : READ_BRAM;
            WAIT_SORT: next_state = DONE_STATE;
            DONE_STATE: next_state = DONE_STATE;
            default: next_state = IDLE;
        endcase
    end

endmodule
