-- Test bech used to simulate a single cycle MIPS Processor
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;

ENTITY tb_MIPS_VHDL IS -- No inputs or outpus for a test bench btu we still declare the entity.
END tb_MIPS_VHDL;

ARCHITECTURE behavior OF tb_MIPS_VHDL IS -- Behavior of the Test Bench
	-- Component Declaration for the single-cycle MIPS Processor in VHDL	-- Same INs and OUTs as MIPS Processor code 
	COMPONENT MIPS_VHDL
		PORT (
			clk : IN STD_LOGIC; -- Clock signal
			reset : IN STD_LOGIC; -- Reset signal
			pc_out : OUT STD_LOGIC_VECTOR(15 DOWNTO 0); -- Output of the program counter, the actual address of the instruction
			alu_result : OUT STD_LOGIC_VECTOR(15 DOWNTO 0) -- Result of the ALU operation
		    --data_val1 : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
		    --data_val2 : OUT STD_LOGIC_VECTOR(15 DOWNTO 0);
		    --reg1 : IN STD_LOGIC_VECTOR(2 DOWNTO 0);
		    --reg2 : IN STD_LOGIC_VECTOR(2 DOWNTO 0)
		);
	END COMPONENT;
	-- Declare signals to link Test Bench at MIPS Processor
	--Inputs
	SIGNAL clk : STD_LOGIC := '0';
	SIGNAL reset : STD_LOGIC := '0';
	--Outputs
	SIGNAL pc_out : STD_LOGIC_VECTOR(15 DOWNTO 0);
	SIGNAL alu_result : STD_LOGIC_VECTOR(15 DOWNTO 0);
	-- Clock period definitions
	CONSTANT clk_period : TIME := 10 ns;
	--SIGNAL data_val1 : STD_LOGIC_VECTOR(15 DOWNTO 0);
	--SIGNAL data_val2  : STD_LOGIC_VECTOR(15 DOWNTO 0);
	--SIGNAL reg1 :  STD_LOGIC_VECTOR(2 DOWNTO 0);
    --SIGNAL reg2 :  STD_LOGIC_VECTOR(2 DOWNTO 0);
	
	
BEGIN
	-- Instantiate the for the single-cycle MIPS Processor in VHDL
	uut : MIPS_VHDL PORT MAP(
		-- uut: Unite under test. This starts the test bench proces
		-- We link the ports of the MIPS processor with the signals of the Test Bench
		clk => clk,
		reset => reset,
		pc_out => pc_out,
		alu_result => alu_result
		--data_val1  => data_val1,
        --data_val2 => data_val2,
        --reg1 => reg1,
        --reg2 => reg2
        --reg2 => reg2
	);
	
	------------------------
	-- Clock process definitions
	------------------------
	clk_process : PROCESS -- Initiation of clock process
	BEGIN
		clk <= '0';
		WAIT FOR clk_period/2;
		clk <= '1';
		WAIT FOR clk_period/2;
	END PROCESS;
	-- The clock will roggle from 0->1 and 1->0 every 1/2 clock period(so 5ns). By doing this we will get an rising edge every 10ns 
	
	------------------------
	-- Stimulus process
	------------------------
	stim_proc : PROCESS -- Initiation of stimulus process
	BEGIN
		reset <= '1';
		WAIT FOR clk_period * 10;
		reset <= '0';
		-- insert stimulus here 
		WAIT; -- Wait without condition will suspend process indefinitely. In test bench it will end the stimulus process
	END PROCESS;
	-- The reset signal is set to 1 for 10*10ns = 100ns. The processor will do nothing then
	-- After the 100ns the processor can start with executing instructions

END;