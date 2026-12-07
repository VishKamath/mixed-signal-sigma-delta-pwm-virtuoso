module timebase_comparator(
input logic clk,
input logic rst_in,
input logic carryout,
input logic [7:0] coarse_duty,
output logic strobe,
output logic pwm_reg
);

logic [8:0] threshold_reg;
logic [7:0] count;

assign strobe =(count==8'd255);

always @(posedge clk or negedge rst_in) begin 
	if(!rst_in) begin 
		pwm_reg<=1'b0;
		threshold_reg<=9'd0;
		count<=8'd0;
	end
	else begin 
		count<=count+1'b1;
		S
		if (count==8'd255) begin 
			threshold_reg <= {1'b0,coarse_duty[7:0]}+carryout;
			
		end
		pwm_reg <= ({1'b0, count} < threshold_reg);
	end
end

endmodule
