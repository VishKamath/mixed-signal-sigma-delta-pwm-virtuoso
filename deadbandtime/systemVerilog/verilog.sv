//systemVerilog HDL for "PWM", "deadbandtime" "systemVerilog"

module deadbandtime(
input logic clk,
input logic rst_in,
input logic pwm_in,
output logic pwm_hs,
output logic pwm_ls
);
logic pwm_d1;
logic pwm_d2;
always_ff @(posedge clk or negedge rst_in) begin 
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
