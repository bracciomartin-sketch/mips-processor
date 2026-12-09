-- Implementaion of CONTROL PATH
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
-- Provides logic types as 'std_logic' and 'std_logic_vector'
-- VHDL code for ALU Control Unit of the MIPS Processor
entity ALU_Control_VHDL is
port(
	  ALU_Control: out std_logic_vector(2 downto 0);
	  -- Output to control the ALU. 3 Bits
	  ALUOp : in std_logic_vector(1 downto 0);
	  -- Input, Operand code like R instruction. 2 bits
	  ALU_Funct : in std_logic_vector(2 downto 0)
	  -- Input, Function code like R instruction. 3 Bits 
	);
end ALU_Control_VHDL;

architecture Behavioral of ALU_Control_VHDL is
begin
process(ALUOp,ALU_Funct)
begin
case ALUOp is
when "00" => 
-- If Operand code = 0 we but the data of the Function code port to the output the the alu control unit. 
 ALU_Control <= ALU_Funct(2 downto 0);

when "01" => 
 ALU_Control <= "001";
 -- Put this value of 3 bits on the output port of the ALU Control Unit.
when "10" => 
 ALU_Control <= "100";
when "11" => 
 ALU_Control <= "000";
when others => ALU_Control <= "000";
-- If other cases default 0 value for ALU_control
end case;
end process;
end Behavioral;