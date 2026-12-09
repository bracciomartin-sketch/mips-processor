LIBRARY IEEE;
USE IEEE.STD_LOGIC_1164.ALL; -- The Std_logic_1164 package is the IEEE standard for describing digital logic values in VHDL (IEEE STD 1164)
USE IEEE.numeric_std.ALL; -- 

-- VHDL code for the data Memory of the MIPS Processor
ENTITY Data_Memory_VHDL IS
	PORT (
		-- ports are the communication channels between entity and outside. (Other entity, test benches, physical hardware)
		clk : IN STD_LOGIC; -- Input
		-- clock signal for singronization
		mem_access_addr : IN STD_LOGIC_VECTOR(15 DOWNTO 0); -- Input, Addres of the register to wich we want to write or read 
		--Specifies the memory address to which data will be written or read.
		mem_write_data : IN STD_LOGIC_VECTOR(15 DOWNTO 0); -- Input
		--Purpose: Provides the data to be written to the specified memory address.
		mem_write_en, mem_read : IN STD_LOGIC; -- Input
		-- mem_write_en: If 1 enable memory to read or write to it. memory read 0/write 1 read
		--        Controls whether a write operation should be performed. 
		--        If mem_write_en is high, the data on mem_write_data will be written to the address specified by mem_access_addr. If mem_write_en is low, no write operation will occur.
		-- mem_read: Signal from COntrol unit. Enables the reading of memory in DataMemory
		mem_read_data : OUT STD_LOGIC_VECTOR(15 DOWNTO 0) -- output
		-- Port to read data from the memory 
	);
END Data_Memory_VHDL; -- End of entity

ARCHITECTURE Behavioral OF Data_Memory_VHDL IS -- Start behavior of data memory
	--Internal signals: signals who are insade a system and this not part of the interface availabale to the outside of the system
	-- signal: used to declare a signal
	-- std_logic_vector(a downto b):  
	SIGNAL i : INTEGER; -- ?
	SIGNAL ram_addr : STD_LOGIC_VECTOR(7 DOWNTO 0);
	-- Initiate signal for the ram addres ( of 8bits size
	TYPE data_mem IS ARRAY (0 TO 255) OF STD_LOGIC_VECTOR (15 DOWNTO 0);
	-- Create a data type. An array of 256x16bits. Will be size of the RAM 
	SIGNAL RAM : data_mem := ((OTHERS => (OTHERS => '0')));
	-- Initiates signal RAM with the type we just create 256x16bits = 4Kb
	-- Sets all the bits to or all the addresses to 0.
BEGIN
	-- <= signal. Inside/outside process. Used in multiple processes
	-- := variable. Only inside process. One process
	ram_addr <= mem_access_addr(8 DOWNTO 1);
	PROCESS (clk)-- clocked process in the FPGA design for single-cycle MIPS. Sequential (one after the other). 
		-- code in process block will only execute when there is a change on the clock signal 
	BEGIN -- begin of the process
		IF (rising_edge(clk)) THEN --If there is an rising edge on the clock (a change for the process)

			IF (mem_write_en = '1') THEN -- If the bite to enable memory writing is on 1 (write enable)
				RAM(to_integer(unsigned(ram_addr))) <= mem_write_data;
				-- Write the data or 'mem_write_data' into the ram that has the adress of ram_addr
			END IF;
		END IF;
	END PROCESS;
	mem_read_data <= RAM(to_integer(unsigned(ram_addr))) WHEN (mem_read = '1') ELSE x"0000";
	-- If mem_read bit = 1 we put the data of the RAM on addres 'ram_addr' onto the output ot the data memory
	-- If mem_read bit = 0 we send x"000"(HEX) 16x0 bits to mem_read_data (output of Data memory block) 
END Behavioral; -- End of behavior