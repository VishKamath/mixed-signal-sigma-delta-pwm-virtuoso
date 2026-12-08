// Created by ihdl
module hrpwm_top(
input wire clk,
input wire rst_in,
input wire [13:0] duty_in,
output reg pwm_hs,
output reg pwm_ls
);
wire strobe;
wire carry_out;
wire pwm_reg;

timebase_comparator tc (.clk(clk),.rst_in(rst_in),.coarse_duty(duty_in[13:6]),.carry_out(carry_out),.strobe(strobe),.pwm_reg(pwm_reg));

sigma_delta_dither sdd (.clk(clk),.rst_in(rst_in),.fine_duty(duty_in[5:0]) ,.strobe(strobe),.carry_out(carry_out));

deadbandtime dbt (.clk(clk),.rst_in(rst_in),.pwm_in(pwm_reg),.pwm_hs(pwm_hs),.pwm_ls(pwm_ls));
endmodule
