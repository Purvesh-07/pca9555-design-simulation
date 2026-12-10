module i2c_front_end(clk,rst_n,scl,sda,
                     sda_s,scl_rise,scl_fall,
                     start_det,stop_det);

input wire clk,rst_n;
input wire scl,sda;

output wire sda_s;
output wire scl_rise;
output wire scl_fall;
output wire start_det;
output wire stop_det;

reg [1:0] scl_sync,sda_sync;
reg scl_d,sda_d;

always @(posedge clk or negedge rst_n)
begin
    if(!rst_n)
    begin
        scl_sync <= 2'b11;
        sda_sync <= 2'b11;

        scl_d <= 1'b1;
        sda_d <= 1'b1;
    end
    else
    begin
        scl_sync <= {scl_sync[0],scl};
        sda_sync <= {sda_sync[0],sda};

        scl_d <= scl_sync[1];
        sda_d <= sda_sync[1];
    end
end

assign sda_s = sda_sync[1];

assign scl_rise = scl_sync[1] & ~scl_d;
assign scl_fall = ~scl_sync[1] & scl_d;

assign start_det = scl_sync[1] &
                   scl_d &
                   sda_d &
                   ~sda_sync[1];

assign stop_det = scl_sync[1] &
                  scl_d &
                  ~sda_d &
                  sda_sync[1];

endmodule
