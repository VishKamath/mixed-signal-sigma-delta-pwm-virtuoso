// Created by ihdl
module deadbandtime(
input wire clk,
input wire rst_in,
input wire pwm_in,
output wire pwm_hs,
output wire pwm_ls
);
reg pwm_d1;
reg pwm_d2;
always @(posedge clk or negedge rst_in) begin 
	if (!rst_in) begin 
		pwm_d1<=0;
		pwm_d2<=0;
	end
	else begin 
		pwm_d1<=pwm_in;
		pwm_d2<=pwm_d1;
	end
end

assign pwm_hs = pwm_in & pwm_d2;
assign pwm_ls = ~pwm_in & ~pwm_d2;

endmodule
