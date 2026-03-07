library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity swing_sensor is
    port(
        clk            : in std_logic;
        reset          : in std_logic;
        digital_output : out std_logic
    );
end swing_sensor;

architecture behav of swing_sensor is
    component ADC is
        port (
            CLOCK : in  std_logic                     := '0';
            CH0   : out std_logic_vector(11 downto 0);
            CH1   : out std_logic_vector(11 downto 0);
            CH2   : out std_logic_vector(11 downto 0);
            CH3   : out std_logic_vector(11 downto 0);
            CH4   : out std_logic_vector(11 downto 0);
            CH5   : out std_logic_vector(11 downto 0);
            CH6   : out std_logic_vector(11 downto 0);
            CH7   : out std_logic_vector(11 downto 0);
            RESET : in  std_logic                     := '0'
        );
    end component;

    signal adc_ch0              : std_logic_vector(11 downto 0);
    signal adc_int              : integer range 0 to 4095;
    signal digital_output_state : std_logic := '0';
	 
	 signal raw_prev      : std_logic := '1';
	 signal hold_counter  : integer range 0 to 1000000 := 0;
begin
    U0: ADC
        port map (
            CLOCK => clk,
            RESET => reset,
            CH0   => adc_ch0,
            CH1   => open,
            CH2   => open,
            CH3   => open,
            CH4   => open,
            CH5   => open,
            CH6   => open,
            CH7   => open
        );

    adc_int <= to_integer(unsigned(adc_ch0));

    process(clk)
		  variable raw_next : std_logic;
    begin
        if rising_edge(clk) then
            if adc_int > 2200 then
                raw_next := '1';
            else
                raw_next := '0';
            end if;
		  
			   raw_prev <= raw_next;
			  
			   if (raw_prev = '1' and raw_next = '0') then
					 hold_counter <= 1000000;
			   elsif hold_counter > 0 then
					 hold_counter <= hold_counter - 1;
			   end if;
			  
			   if (raw_next = '0') or (hold_counter > 0) then
					 digital_output_state <= '0';
			   else
					 digital_output_state <= '1';
			   end if;
			end if;
    end process;

    digital_output <= digital_output_state;
end behav;
