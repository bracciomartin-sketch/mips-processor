LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL;
USE IEEE.std_logic_signed.ALL;
ENTITY MIPS_VHDL IS
	PORT (
		clk, reset : IN STD_LOGIC;
		-- Input clock for synchronisation the operations
		-- Input reset port to init ou reset the processor state
		pc_out, alu_result : OUT STD_LOGIC_VECTOR(15 DOWNTO 0)
		-- Output port with the current program counter
		-- Output port with the result of the ALU
		--data_val1 : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
		--data_val2 : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
		--reg1 : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
		--reg2 : IN STD_LOGIC_VECTOR(2 DOWNTO 0)
	);
END MIPS_VHDL;

-- Architecture declaration
ARCHITECTURE Behavioral OF MIPS_VHDL IS
	-- This are all the signals used internally for the MIPS processor
	SIGNAL reg_write_dest : STD_LOGIC_VECTOR(2 DOWNTO 0); -- In Register, Out Mux between IM and Reg
	SIGNAL reg_write_data : STD_LOGIC_VECTOR(15 DOWNTO 0); -- In Reg, Out Mux after DataMemory
	SIGNAL reg_read_addr_1 : STD_LOGIC_VECTOR(2 DOWNTO 0); -- In Reg, Out IM
	SIGNAL reg_read_data_1 : STD_LOGIC_VECTOR(15 DOWNTO 0); -- Out Reg, In ALU
	SIGNAL reg_read_addr_2 : STD_LOGIC_VECTOR(2 DOWNTO 0); -- In Reg, Out IM
	SIGNAL reg_read_data_2 : STD_LOGIC_VECTOR(15 DOWNTO 0); -- Out Reg, Out MUX between Reg and ALU
	-- All those signals are the OUTPUTS of the CONTROL UNIT
	SIGNAL sign_or_zero : STD_LOGIC; -- In Sign Extend unit
	SIGNAL jump : STD_LOGIC; -- In MUX2 (Control signal) afther right ADD
	SIGNAL branch : STD_LOGIC; -- In MUX1 (Control signal) afther right ADD
	SIGNAL mem_read : STD_LOGIC; -- In DataMemory
	SIGNAL mem_write : STD_LOGIC; -- In DataMemory
	SIGNAL alu_src : STD_LOGIC; -- In MUX between Reg and ALU (Control signal)
	SIGNAL reg_write  : STD_LOGIC; -- In Reg
	SIGNAL reg_dst, mem_to_reg, alu_op : STD_LOGIC_VECTOR(1 DOWNTO 0);
			-- reg_dst: In MUX between IM and Reg. 
			-- mem_to_reg: In MUX after DM
			-- alu_op: In Jump Register controler
	SIGNAL pc_current : STD_LOGIC_VECTOR(15 DOWNTO 0); -- Out PC, current address of instructions 
	SIGNAL pc_next, pc2 : STD_LOGIC_VECTOR(15 DOWNTO 0); 
	-- pc_next: IN PC, Out 3th Mux after right ADD unit.  
	-- pc2: Out left ADD unit, In Right ADD unit, In Mux1 after right ADD unit
	SIGNAL instr : STD_LOGIC_VECTOR(15 DOWNTO 0); 
	-- Out IM, IN CU ,IN Reg, In MUX between IM and Reg, In Sign Extend, In Jump Register Control, In shift-left unit
	SIGNAL sign_ext_im, read_data2, zero_ext_im, imm_ext : STD_LOGIC_VECTOR(15 DOWNTO 0);
	-- sign_ext_im: Out Sign extend unit, In Mux between Reg and DM, In Left ADD unit
	-- read_data2: Out Mux between Reg and ALu, In ALU
	-- zero_ext_im: 
	-- imm_ext: Out Sign extend unit, 
	SIGNAL JRControl : STD_LOGIC; -- Out JR control, In Mux3
	SIGNAL ALU_Control : STD_LOGIC_VECTOR(2 DOWNTO 0); -- Out ALU control, In ALU
	SIGNAL ALU_out : STD_LOGIC_VECTOR(15 DOWNTO 0); -- Output of ALU, In DM
	SIGNAL zero_flag : STD_LOGIC; -- Out ALU, In AND port
	SIGNAL im_shift_1, PC_j, PC_beq, PC_4beq, PC_4beqj, PC_jr : STD_LOGIC_VECTOR(15 DOWNTO 0);
	-- im_shift_1:
	-- PC_j: Out shift-left unit, In Mux2
	-- PC_beq: Out ADD operation, In Mux1
	-- PC_4beq: Out Mux1, In Mux2 
	-- PC_4beqj: Out Mux2, In Mux3 
	-- PC_jr: In Mux3 , Out Reg
	SIGNAL beq_control : STD_LOGIC; -- Out AND port, In MUX1
	SIGNAL jump_shift_1 : STD_LOGIC_VECTOR(14 DOWNTO 0);-- Out PC, IN left ADD unit
	SIGNAL mem_read_data : STD_LOGIC_VECTOR(15 DOWNTO 0);-- Out DM, In Mux after DM
	SIGNAL no_sign_ext : STD_LOGIC_VECTOR(15 DOWNTO 0); 
	SIGNAL tmp1 : STD_LOGIC_VECTOR(8 DOWNTO 0); -- Signal for Sign extend function
BEGIN

	---------------------------
	-- PROGRAM COUNTER
	--------------------------
	-- Keeps track of the current instruction executing
	PROCESS (clk, reset) -- process that activates when changing of clock or reset port
	BEGIN
		IF (reset = '1') THEN
			pc_current <= x"0000";
			-- If reset bit = 1, we set intern signal pc_current (counter) to 0. No extra operation 
		ELSIF (rising_edge(clk)) THEN
			pc_current <= pc_next;
			-- If it's an rising edge (new sequence) of the clock we put the address of the next instruction  
			-- into the IS pc_current to execute a new operation 
		END IF;
	END PROCESS;
	pc2 <= pc_current + x"0002";
	-- To the current address of the counter we add 2x 4bits. 
	-- The will give addres of next instruction. Put this in internal signal "pc2" 
	-- OUTPUT of 1st ADD operation 

	--------------------------
	-- INSTRUCTION MEMORY 
	--------------------------
	Instruction_Memory : ENTITY work.Instruction_Memory_VHDL
		PORT MAP
	-- PORT MAPPING: Connect 'signals from high level'(MIPS) => 'ports of lower level' (Instrucion memory) 
	(
	pc => pc_current,
	instruction => instr
	);
	-- jump shift left 1
	jump_shift_1 <= instr(13 DOWNTO 0) & '0';
	
	---------------------------------------------------------------------------        
	-- CONTROL UNIT
	---------------------------------------------------------------------------        
	control : ENTITY work.control_unit_VHDL
		PORT MAP
	-- PORT MAPPING: Connect 'ports of lower level' (CONTROL UNIT) => 'signals from high level'(MIPS)
	(reset => reset,
	opcode => instr(15 DOWNTO 13), -- LL opcode is only the 3 bits of the HL instr
	reg_dst => reg_dst,
	mem_to_reg => mem_to_reg,
	alu_op => alu_op,
	jump => jump,
	branch => branch,
	mem_read => mem_read,
	mem_write => mem_write,
	alu_src => alu_src,
	reg_write => reg_write,
	sign_or_zero => sign_or_zero
	);
	
	---------------------------------------------------------------------------        
	-- Multiplexer between Instruction Memory and Register. -> reg_write_dest
	---------------------------------------------------------------------------        
	reg_write_dest <= "111" WHEN reg_dst = "10" ELSE
		instr(6 DOWNTO 4) WHEN reg_dst = "01" ELSE
		instr(9 DOWNTO 7);
	-- If the 2bite reg_dst comming from the CONTROL UNIT = "10" -> 111 (Fixed value, next of operations will not depend on the instruction data)
	-- if reg_dst = "01" -> instr(6 downto 4) (register destination of R format)
	-- Others -> instr(9 downto 7) (register target of R format)

	---------------------------------------------------------------------------        
	-- REGISTER FILE
	---------------------------------------------------------------------------        
	reg_read_addr_1 <= instr(12 DOWNTO 10); -- Register Source from instructions
	reg_read_addr_2 <= instr(9 DOWNTO 7); -- Register Target from instructions
	register_file : ENTITY work.register_file_VHDL
		PORT MAP
	-- PORT MAPPING: Connect 'ports of lower level' (REGISTER FILE) => 'signals from high level'(MIPS)
	(
	clk => clk,
	rst => reset,
	reg_write_en => reg_write,
	reg_write_dest => reg_write_dest,
	reg_write_data => reg_write_data,
	reg_read_addr_1 => reg_read_addr_1,
	reg_read_data_1 => reg_read_data_1,
	reg_read_addr_2 => reg_read_addr_2,
	reg_read_data_2 => reg_read_data_2
	);
	
	---------------------------------------------------------------------------        
	-- SIGN EXTEND Unit
	---------------------------------------------------------------------------        
	tmp1 <= (OTHERS => instr(6));
	-- Put the 9 bits of tempory signal 'tmp1' 
	-- as the 7th bit of instructions (register destination + function)
	sign_ext_im <= tmp1 & instr(6 DOWNTO 0);
	-- Concatenates the 9 bits of temp1 with the 7 bits of instr
	zero_ext_im <= "000000000" & instr(6 DOWNTO 0);
	-- Concatenate 9x0bits with the 7 first bits of instr. 
	imm_ext <= sign_ext_im WHEN sign_or_zero = '1' ELSE zero_ext_im;
	-- If sign_or_zero = 1 -> Choose Sign extend. 16 bits of sign_ext_im
	-- If = 0 -> Choose Zero extend. 16 bits of zero_ext_im 
	-- imm_ext OUTPUT of Sign extend unit

	---------------------------------------------------------------------------        
	-- Jump Register control unit
	---------------------------------------------------------------------------        
	JRControl <= '1' WHEN ((alu_op = "00") AND (instr(3 DOWNTO 0) = "1000")) ELSE '0';
	-- If output of CONTROL UNIT alu_up = 00 AND function bits of instruction = 1000
	-- Output of Jump register equals to 1. We'll need a jump operation
	-- Else JRControl output = 0. No jump operation

	---------------------------------------------------------------------------        
	-- ALU CONTROL UNIT
	---------------------------------------------------------------------------        
	ALUControl : ENTITY work.ALU_Control_VHDL PORT MAP
		(
		-- PORT MAPPING: Connect 'ports of lower level' (ALU CONTROL UNIT) => 'signals from high level'(MIPS)
		ALUOp => alu_op,
		ALU_Funct => instr(2 DOWNTO 0), -- Function part of the 16bits instruction format
		ALU_Control => ALU_Control --> INPUT of ALU CONTROL UNIT
		);

	---------------------------------------------------------------------------        
	-- MUX between REGISTERS and ALU
	---------------------------------------------------------------------------        
	-- multiplexer alu_src
	read_data2 <= imm_ext WHEN alu_src = '1' ELSE reg_read_data_2;
	-- If alu_scr from CONTROL UNIT = 1 we use the OUTPUT imm_ext of Sign extend as OUTPUT of the MUX
	-- Else we just use the OUTPUT of the Register UNIT reg_read_data_2.

	---------------------------------------------------------------------------        
	-- ALU UNIT
	---------------------------------------------------------------------------        
	alu : ENTITY work.ALU_VHDL PORT MAP
		(
		-- PORT MAPPING: Connect 'ports of lower level' (ALU UNIT) => 'signals from high level'(MIPS)
		a => reg_read_data_1,
		
		b => read_data2,
		alu_control => ALU_Control,
		alu_result => ALU_out,
		zero => zero_flag
		);

	-- Immediate Shift and Branching
	-- immediate shift 1
	im_shift_1 <= imm_ext(14 DOWNTO 0) & '0';
	-- imm_ext sign-extended immediate value 
	no_sign_ext <= (NOT im_shift_1) + x"0001";
	---------------------------------------------------------------------------        
	-- PC beq ADD
	---------------------------------------------------------------------------        
	PC_beq <= (pc2 - no_sign_ext) WHEN im_shift_1(15) = '1' ELSE (pc2 + im_shift_1);
	-- If 16th bit of im_shift_1 = 1 
	-- PC_beq is output of the ADD operation
	
	---------------------------------------------------------------------------        
	-- AND logical port beq control
	---------------------------------------------------------------------------        
	beq_control <= branch AND zero_flag;
	-- OUTPUT of AND port. AND port between branch output of CONTROL UNIT and Zeroflag of ALU unit

	---------------------------------------------------------------------------        
	-- MUX1
	---------------------------------------------------------------------------        

	PC_4beq <= PC_beq WHEN beq_control = '1' ELSE pc2;
	-- If OUTPUT AND port = 1 -> output of MUX1 is OUTPUT of 2nd ADD operator
	-- Else OUTPUT of MUX1 = pc2. pc2 is OUTPUT of 1st ADD.
	
	---------------------------------------------------------------------------        
	-- Shift LEFT Unit
	---------------------------------------------------------------------------        
	PC_j <= pc2(15) & jump_shift_1;
	-- PC_J is the complete jump address when we have a jump instruction

	---------------------------------------------------------------------------        
	-- MUX2
	---------------------------------------------------------------------------        
	PC_4beqj <= PC_j WHEN jump = '1' ELSE PC_4beq;
	-- If jump signal of Control unit = 1. Output of MUX2 is shifting
	-- Else  output MUX2 is OUTPUT MUX1

	-- Jump to Address in Register
	PC_jr <= reg_read_data_1;
	-- Assigns the value of reg_read_data_1 (Register Output) to PC_jr. 

	---------------------------------------------------------------------------        
	-- MUX3
	---------------------------------------------------------------------------        
	pc_next <= PC_jr WHEN (JRControl = '1') ELSE PC_4beqj;
	-- If the Jump register output = 1 -> assigne the value of Pc_jr to output of the mux. 
	-- This will be the next intruction do execute. 
	
	---------------------------------------------------------------------------        
	-- DATA MEMORY
	---------------------------------------------------------------------------        
	data_memory : ENTITY work.Data_Memory_VHDL PORT MAP
		(
		clk => clk,
		mem_access_addr => ALU_out,
		mem_write_data => reg_read_data_2,
		mem_write_en => mem_write,
		mem_read => mem_read,
		mem_read_data => mem_read_data
		);
	---------------------------------------------------------------------------        
	-- MUX after DataMemory
	---------------------------------------------------------------------------        
	reg_write_data <= pc2 WHEN (mem_to_reg = "10") ELSE
		mem_read_data WHEN (mem_to_reg = "01") ELSE ALU_out;
	-- IF output of CONTROL UNIT mem_to_reg = 10 -> INPUT of Register reg_write_data = the new inscruction address
	-- If output of CONTROL UNIT mem_to_reg = 01 -> Output of the DataMemory
	-- Else output of ALU 
	
	
	---------------------------------------------------------------------------        
	-- OUTPUT 
	---------------------------------------------------------------------------        

	pc_out <= pc_current; -- Output PORT of the MIPS Processor with the address of the current instruction
	alu_result <= ALU_out; -- Output PORT of the MIPS Processors get the value of the Output of the ALU assigned 
    --data_val1 <= reg_read_data_1;
    --data_val2 <= reg_read_data_2;
    --reg1 <= reg_read_addr_1;
    --reg2 <=reg_read_addr_2;
END Behavioral;