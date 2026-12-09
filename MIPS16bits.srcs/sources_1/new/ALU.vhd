-- fpga4student.com: FPGA projects, Verilog projects, VHDL projects
-- VHDL project: VHDL code for single-cycle MIPS Processor
LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
-- Provides logic types as 'std_logic' and 'std_logic_vector'
USE IEEE.STD_LOGIC_signed.ALL;
-- Allow arithmetic operations 

-- VHDL code for ALU of the MIPS Processor
ENTITY ALU_VHDL IS
	-- Defines ALU_VHDL entity with the following ports:
	PORT (
		a, b : IN STD_LOGIC_VECTOR(15 DOWNTO 0);
		-- Define 2 Input signal of 16 bits for the operation. Source and target
		alu_control : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
		-- signal that determines what operation it will be. 3bits = 8 options
		alu_result : OUT STD_LOGIC_VECTOR(15 DOWNTO 0); -- ALU Output Result
		-- Output of the ALU. Size of 16 bits 
		zero : OUT STD_LOGIC -- Zero Flag
		-- Signal of one bit. 1 = Answer if zero. To be sure the answer is 0 and not missing data. 
	);
END ALU_VHDL;

ARCHITECTURE Behavioral OF ALU_VHDL IS -- Part to define the behavior of the ALU block
	SIGNAL result : STD_LOGIC_VECTOR(15 DOWNTO 0);
	--Internal signal to store the result of the operation. 16 bits

BEGIN
	PROCESS (alu_control, a, b)
		-- The process will be triggerd if there is a change ont the ports a,b or alu_control. 
	BEGIN
		CASE alu_control IS
				-- If one of the ports changed we look at the value of alu_control and perform the chosen operation. 
			WHEN "000" =>
				result <= a + b;
				-- add the bits of the ports and stores it in the internal signal 'result'
			WHEN "001" =>
				result <= a - b;
				-- sub the bits of the ports and stores it in the internal signal 'result'
			WHEN "010" =>
				result <= a AND b;
				-- Performs an AND operation on the 16bits
			WHEN "011" =>
				result <= a OR b;
				-- Performs an OR operation on the 16bits
			WHEN "100" =>
				IF (a < b) THEN
					result <= x"0001";
				ELSE
					result <= x"0000";
				END IF;
			WHEN OTHERS => result <= a + b;
				--Defautl operation add when alu_control input is none of the cases
		END CASE;
	END PROCESS;
	zero <= '1' WHEN result = x"0000" ELSE '0';
	-- If value of 'result' signal = 0 sets the internal signal 'zero' to 1. Otherwise to 0.
	alu_result <= result;
	-- Put the data of the internal signal 'result' to the output port 'alu_result' of ALU 
END Behavioral;