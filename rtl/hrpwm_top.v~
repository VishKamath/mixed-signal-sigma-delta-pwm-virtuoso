module hrpwm_top(
input logic clk,
input logic rst_in,
input logic [13:0] duty_in,
output logic pwm_hs,
output logic pwm_ls
);
logic strobe;
logic carry_out;
logic pwm_reg;

timebase_comparator tc (.clk(clk),.rst_in(rst_in),.coarse_duty(duty_in[13:6]),.carry_out(carry_out),.strobe(strobe),.pwm_reg(pwm_reg));

sigma_delta_dither sdd (.clk(clk),.rst_in(rst_in),.fine_duty(duty_in[5:0]) ,.strobe(strobe),.carry_out(carry_out));

deadbandtime dbt (.clk(clk),.rst_in(rst_in),.pwm_in(pwm_reg),.pwm_hs(pwm_hs),.pwm_ls(pwm_ls));
endmodule
