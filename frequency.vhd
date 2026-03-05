library ieee;
use ieee.std_logic_1164.all;

entity frequency is
	generic (pulse: integer := 25000000);
	port (fpga_clk: in std_logic;
			new_clk: out std_logic
			);
end frequency;

architecture behavior of frequency is
	signal temp_clk: std_logic := '0';
begin
	process(fpga_clk)
		variable cont: integer := 0;
	begin
		if (rising_edge(fpga_clk)) then
			cont := cont + 1;
			if (cont = pulse) then
				temp_clk <= NOT temp_clk;
				cont := 0;
			end if;
		end if;
	end process;
	new_clk <= temp_clk;
end behavior;