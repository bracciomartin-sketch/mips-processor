library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
USE IEEE.numeric_std.all;  
-- VHDL code for the register file of the MIPS Processor
entity register_file_VHDL is
port (
 clk,rst: in std_logic;
 -- Clock signal for synchronizing signals
 -- Reset signal to synchronize operations
 reg_write_en: in std_logic;
 -- Input that enables writing. 1 = writing enabled
 reg_write_dest: in std_logic_vector(2 downto 0);
 -- Input
 reg_write_data: in std_logic_vector(15 downto 0);
 --Input
 reg_read_addr_1: in std_logic_vector(2 downto 0);
 --Input
 reg_read_addr_2: in std_logic_vector(2 downto 0);
 --Input
 reg_read_data_1: out std_logic_vector(15 downto 0); 
 -- Output
 reg_read_data_2: out std_logic_vector(15 downto 0)
 --Output
);
end register_file_VHDL;

architecture Behavioral of register_file_VHDL is
type reg_type is array (0 to 7 ) of std_logic_vector (15 downto 0);
-- Definition of type 'reg_type': Array of 8x16bits 
signal reg_array: reg_type;
-- Internal signal 'reg_array' with the type we just defined
begin
 process(clk,rst) 
 -- If change on clock port or reset port
 begin
 if(rst='1') then
 -- If the reset input  equals 1 we put the following values on the 16bit array.
   reg_array(0) <= x"0001";
   reg_array(1) <= x"0002";
   reg_array(2) <= x"0003";
   reg_array(3) <= x"0004";
   reg_array(4) <= x"0005";
   reg_array(5) <= x"0006";
   reg_array(6) <= x"0007";
   reg_array(7) <= x"0008";
 elsif(rising_edge(clk)) then
 
   if(reg_write_en='1') then
   -- If the clock has an rising edge and the enable bit = 1 
 
    reg_array(to_integer(unsigned(reg_write_dest))) <= reg_write_data;
    -- We write in the array an 16 bit value (reg_write_data) into the register specified by the adress of reg_write_dest
   end if;
 end if;
 end process;

 reg_read_data_1 <= x"0000" when reg_read_addr_1 = "000" else reg_array(to_integer(unsigned(reg_read_addr_1)));
 reg_read_data_2 <= x"0000" when reg_read_addr_2 = "000" else reg_array(to_integer(unsigned(reg_read_addr_2)));
-- If the value of 'reg_read_addr_1' = 0 we write 0 into reg_read_data_1. 
-- Other wise we write the value of 16 bits of the array with the addres of 'reg_read_addr_1'
end Behavioral;