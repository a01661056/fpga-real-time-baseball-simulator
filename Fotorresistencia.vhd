library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity fotorresistencia is
	port(clk: in std_logic;
			reset: in std_logic;
			led: out std_logic
			);
end fotorresistencia;

architecture behav of fotorresistencia is

	component ADC is
		port (
			CLOCK : in  std_logic                     := '0'; --      clk.clk
			CH0   : out std_logic_vector(11 downto 0);        -- readings.CH0
			CH1   : out std_logic_vector(11 downto 0);        --         .CH1
			CH2   : out std_logic_vector(11 downto 0);        --         .CH2
			CH3   : out std_logic_vector(11 downto 0);        --         .CH3
			CH4   : out std_logic_vector(11 downto 0);        --         .CH4
			CH5   : out std_logic_vector(11 downto 0);        --         .CH5
			CH6   : out std_logic_vector(11 downto 0);        --         .CH6
			CH7   : out std_logic_vector(11 downto 0);        --         .CH7
			RESET : in  std_logic                     := '0'  --    reset.reset
		);
	
	end component;

	signal adc_ch0 : std_logic_vector(11 downto 0);
   signal adc_int: integer range 0 to 4095;
	signal led_state: std_logic := '0';
	
begin
	
	U0: ADC port map(
        CLOCK => clk,
        RESET => reset,
        CH0 => adc_ch0,
        CH1 => open,
        CH2 => open,
        CH3 => open,
        CH4 => open,
        CH5 => open,
        CH6 => open,
        CH7 => open
    );
	 
	adc_int <= to_integer(unsigned(adc_ch0));


	
	process(clk)
	begin
		if rising_edge(clk) then
		
			if adc_int > 2200 then
				led_state <= '0';
			else
				led_state <= '1';
			end if;
			
		end if;
		
	end process;
	
	led <= led_state;


end behav;


