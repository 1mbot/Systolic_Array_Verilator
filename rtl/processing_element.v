module processing_element #(
    parameter DATA_WIDTH = 16,
    parameter ACC_WIDTH  = 32
)(
    input                             clk,
    input                             reset,
    input signed [DATA_WIDTH-1:0]     ain,
    input signed [DATA_WIDTH-1:0]     bin,
    output reg signed [DATA_WIDTH-1:0] aout,
    output reg signed [DATA_WIDTH-1:0] bout,
    output reg signed [ACC_WIDTH-1:0]  cout
);


    always @(posedge clk or posedge reset) begin
        if (reset) begin
            aout <= 0;
            bout <= 0;
            cout <= 0;
        end else begin
            aout <= ain;
            bout <= bin;
            cout <= cout + (ain * bin);
        end
    end
endmodule
