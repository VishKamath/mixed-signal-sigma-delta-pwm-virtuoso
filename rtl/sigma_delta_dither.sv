module sigma_delta_dither(
input logic clk,
input logic rst_in,
input logic strobe,
input logic [5:0] fine_duty,
output logic carry_out
);
logic [5:0] sigma_accum;

always @(posedge clk or negedge rst_in) begin
	if (!rst_in) begin 
		sigma_accum<=6'd0;
		carry_out<=0;
	end
	else begin 
		if (strobe) begin 		
			{carry_out,sigma_accum}<=sigma_accum+fine_duty;
			
		end
	end
	
end

endmodule
