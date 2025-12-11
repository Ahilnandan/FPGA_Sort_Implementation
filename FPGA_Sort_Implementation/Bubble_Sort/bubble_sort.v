module bubble_sort 
#(parameter NUM_VALS = 5, parameter SIZE = 16)
(
    input wire clk,
    input wire [NUM_VALS*SIZE-1:0] in,
    output reg [NUM_VALS*SIZE-1:0] out
);
reg [SIZE-1:0] array [0:NUM_VALS-1];
reg [SIZE-1:0] temp;
integer i, j;
always @(posedge clk) begin
    // load input to array
    for (i = 0; i < NUM_VALS; i = i + 1)
        array[i] <= in[i*SIZE +: SIZE];
    // bubble sort logic
    for (i = 0; i < NUM_VALS-1; i = i + 1) begin
        for (j = 0; j < NUM_VALS-1-i; j = j + 1) begin
            if (array[j] > array[j+1]) begin
                temp = array[j];
                array[j] = array[j+1];
                array[j+1] = temp;
            end
        end
    end
    // assign sorted array to output
    for (i = 0; i < NUM_VALS; i = i + 1)
        out[i*SIZE +: SIZE] <= array[i];
end
endmodule
