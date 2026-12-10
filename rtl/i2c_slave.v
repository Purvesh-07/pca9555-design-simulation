module i2c_slave(clk,rst_n,
                 sda_s,scl_rise,scl_fall,start_det,stop_det,
                 dev_addr,
                 sda_oe,
                 wr_en,wr_addr,wr_data,
                 rd_addr,rd_data,
                 rd_strobe,rd_strobe_addr);

input wire clk,rst_n;

input wire sda_s;
input wire scl_rise;
input wire scl_fall;
input wire start_det;
input wire stop_det;

input wire [2:0] dev_addr;

output reg sda_oe;

output reg wr_en;
output reg [2:0] wr_addr;
output reg [7:0] wr_data;

output wire [2:0] rd_addr;
input wire [7:0] rd_data;

output reg rd_strobe;
output reg [2:0] rd_strobe_addr;

parameter S_IDLE     = 4'd0,
          S_ADDR     = 4'd1,
          S_ADDR_ACK = 4'd2,
          S_CMD      = 4'd3,
          S_CMD_ACK  = 4'd4,
          S_WR       = 4'd5,
          S_WR_ACK   = 4'd6,
          S_RD       = 4'd7,
          S_RD_ACK   = 4'd8;

reg [3:0] state;
reg [3:0] bitcnt;

reg [7:0] sh;
reg [7:0] tx_sh;

reg [2:0] cmd;
reg [2:0] rd_last;

reg rw;
reg nack;

assign rd_addr = cmd;

always @(posedge clk or negedge rst_n)
begin

    if(!rst_n)
    begin
        state <= S_IDLE;
        bitcnt <= 4'd0;

        sh <= 8'h00;
        tx_sh <= 8'h00;

        cmd <= 3'd0;
        rd_last <= 3'd0;

        rw <= 1'b0;
        nack <= 1'b0;

        sda_oe <= 1'b0;

        wr_en <= 1'b0;
        wr_addr <= 3'd0;
        wr_data <= 8'h00;

        rd_strobe <= 1'b0;
        rd_strobe_addr <= 3'd0;
    end

    else
    begin

        wr_en <= 1'b0;
        rd_strobe <= 1'b0;

        if(stop_det)
        begin
            state <= S_IDLE;
            sda_oe <= 1'b0;
            bitcnt <= 4'd0;
        end

        else if(start_det)
        begin
            state <= S_ADDR;
            sda_oe <= 1'b0;
            bitcnt <= 4'd0;
        end

        else
        begin

            case(state)

            S_IDLE:
                begin
                end

            S_ADDR,
            S_CMD,
            S_WR:
                begin

                    if(scl_rise && bitcnt < 4'd8)
                    begin
                        sh <= {sh[6:0],sda_s};
                        bitcnt <= bitcnt + 1;
                    end

                    else if(scl_fall && bitcnt == 4'd8)
                    begin

                        bitcnt <= 4'd0;

                        case(state)

                        S_ADDR:
                            begin
                                if(sh[7:1] == {4'b0100,dev_addr})
                                begin
                                    rw <= sh[0];
                                    sda_oe <= 1'b1;
                                    state <= S_ADDR_ACK;
                                end

                                else
                                    state <= S_IDLE;
                            end

                        S_CMD:
                            begin
                                cmd <= sh[2:0];
                                sda_oe <= 1'b1;
                                state <= S_CMD_ACK;
                            end

                        S_WR:
                            begin
                                wr_en <= 1'b1;
                                wr_addr <= cmd;
                                wr_data <= sh;

                                cmd[0] <= ~cmd[0];

                                sda_oe <= 1'b1;
                                state <= S_WR_ACK;
                            end

                        endcase

                    end

                end

            S_ADDR_ACK:
                begin

                    if(scl_fall)
                    begin

                        if(rw)
                        begin
                            tx_sh <= rd_data;
                            sda_oe <= ~rd_data[7];
                            bitcnt <= 4'd0;
                            state <= S_RD;
                        end

                        else
                        begin
                            sda_oe <= 1'b0;
                            state <= S_CMD;
                        end

                    end

                end

            S_CMD_ACK:
                begin
                    if(scl_fall)
                    begin
                        sda_oe <= 1'b0;
                        state <= S_WR;
                    end
                end

            S_WR_ACK:
                begin
                    if(scl_fall)
                    begin
                        sda_oe <= 1'b0;
                        state <= S_WR;
                    end
                end

            S_RD:
                begin

                    if(scl_rise && bitcnt < 4'd8)
                        bitcnt <= bitcnt + 1;

                    else if(scl_fall)
                    begin

                        if(bitcnt == 4'd8)
                        begin
                            sda_oe <= 1'b0;
                            rd_last <= cmd;

                            cmd[0] <= ~cmd[0];

                            bitcnt <= 4'd0;
                            state <= S_RD_ACK;
                        end

                        else
                        begin
                            sda_oe <= ~tx_sh[6];
                            tx_sh <= {tx_sh[6:0],1'b0};
                        end

                    end

                end

            S_RD_ACK:
                begin

                    if(scl_rise)
                    begin
                        nack <= sda_s;

                        rd_strobe <= 1'b1;
                        rd_strobe_addr <= rd_last;
                    end

                    else if(scl_fall)
                    begin

                        if(nack)
                        begin
                            sda_oe <= 1'b0;
                            state <= S_IDLE;
                        end

                        else
                        begin
                            tx_sh <= rd_data;
                            sda_oe <= ~rd_data[7];
                            bitcnt <= 4'd0;
                            state <= S_RD;
                        end

                    end

                end

            default:
                state <= S_IDLE;

            endcase

        end

    end

end

endmodule
