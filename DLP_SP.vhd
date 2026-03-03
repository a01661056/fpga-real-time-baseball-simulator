library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity DLP_SP is
	generic (approach_ticks: integer := 3;
				hit_ticks: integer := 1;
				anim_ticks: integer := 5
				);
	port (de10_clk: in std_logic;
			reset: in std_logic;
			ready: in std_logic;
			swing_sensor: in std_logic;
			state: out std_logic_vector(4 downto 0);
			current_base: out std_logic_vector(2 downto 0);
			strikes: out std_logic_vector(1 downto 0);
			win: out std_logic;
			game_over: out std_logic
			);
end DLP_SP;

architecture behavior of DLP_SP is
	type state_t is (s0,s1,s2,s3,s4,s5,s6,s7,s8,s9,s10,s11,s12,s13,s14,s15,s16,s17,s18,s19);
	
	component frequency is
		generic(pulse: integer := 25000000);
		port (fpga_clk: in std_logic;
				new_clk: out std_logic
				);
	end component frequency;
	
	signal current_state: state_t := s0;
	signal next_state: state_t := s0;
	signal base_count: integer range 0 to 4 := 0;
	signal next_base_count: integer range 0 to 4 := 0;
	signal strike_count: integer range 0 to 3 := 0;
	signal next_strike_count: integer range 0 to 3 := 0;
	signal tick_counter: integer range 0 to 100 := 0;
	signal state_done: std_logic;
	signal clk: std_logic;
	
begin
	CLOCK_ONE_TENTH: frequency generic map(2500000) port map(de10_clk, clk);
	
	process(current_state, tick_counter)
	begin
		state_done <= '0';
		
		case current_state is
			when s2 | s3 =>
				if tick_counter >= approach_ticks - 1 then
					state_done <= '1';
				end if;
			
			when s4 | s5 | s6 | s7 | s8 | s9 | s10 | s11 | s12 | s13 | s14 =>
				if tick_counter >= hit_ticks - 1 then
					state_done <= '1';
				end if;
			
			when s16 | s17 | s18 | s19 =>
				if tick_counter >= anim_ticks - 1 then
					state_done <= '1';
				end if;
			
			when others =>
				state_done <= '1';
		end case;
	end process;
	
	process(clk, reset)
	begin
		if reset = '1' then
			current_state <= s0;
			base_count <= 0;
			strike_count <= 0;
			tick_counter <= 0;
		elsif rising_edge(clk) then
			current_state <= next_state;
			base_count <= next_base_count;
			strike_count <= next_strike_count;
			if current_state /= next_state then
				tick_counter <= 0;
			else
				case current_state is
					when s2 | s3 =>
						if tick_counter < approach_ticks - 1 then
							tick_counter <= tick_counter + 1;
						end if;
						
					when s4 | s5 | s6 | s7 | s8 | s9 | s10 | s11 | s12 | s13 | s14 =>
						if tick_counter < hit_ticks - 1 then
							tick_counter <= tick_counter + 1;
						end if;
			
					when s16 | s17 | s18 | s19 =>
						if tick_counter < anim_ticks - 1 then
							tick_counter <= tick_counter + 1;
						end if;
					
					when others =>
						tick_counter <= 0;
				end case;
			end if;
		end if;
	end process;
	
	process(current_state, ready, swing_sensor, state_done, base_count, strike_count)
		variable updated_base: integer range 0 to 6;
	begin
		next_state <= current_state;
		next_base_count <= base_count;
		next_strike_count <= strike_count;
		
		case current_state is
			when s0 =>
				if ready = '1' then
					next_state <= s1;
				end if;
				
			when s1 =>
				next_base_count <= 0;
				next_strike_count <= 0;
				next_state <= s2;
				
			when s2 =>
				if swing_sensor = '1' then
					next_state <= s15;
				elsif state_done = '1' then
					next_state <= s3;
				end if;
				
			when s3 =>
				if swing_sensor = '1' then
					next_state <= s15;
				elsif state_done = '1' then
					next_state <= s4;
				end if;
			
			when s4 =>
				if swing_sensor = '1' then
					next_state <= s16;
				elsif state_done = '1' then
					next_state <= s5;
				end if;
				
			when s5 =>
				if swing_sensor = '1' then
					if strike_count < 2 then
						next_strike_count <= strike_count + 1;
					end if;
					next_state <= s2;
				elsif state_done = '1' then
					next_state <= s6;
				end if;
				
			when s6 =>
				if swing_sensor = '1' then
					next_state <= s17;
				elsif state_done = '1' then
					next_state <= s7;
				end if;

			when s7 =>
				if swing_sensor = '1' then
					next_state <= s18;
				elsif state_done = '1' then
					next_state <= s8;
				end if;

			when s8 =>
				if swing_sensor = '1' then
					next_state <= s19;
				elsif state_done = '1' then
					next_state <= s9;
				end if;				

			when s9 =>
				if swing_sensor = '1' then
					next_state <= s18;
				elsif state_done = '1' then
					next_state <= s10;
				end if;	

			when s10 =>
				if swing_sensor = '1' then
					next_state <= s17;
				elsif state_done = '1' then
					next_state <= s11;
				end if;

			when s11 =>
				if swing_sensor = '1' then
					if strike_count < 2 then
						next_strike_count <= strike_count + 1;
					end if;
					next_state <= s2;
				elsif state_done = '1' then
					next_state <= s12;
				end if;
				
			when s12 =>
				if swing_sensor = '1' then
					next_state <= s16;
				elsif state_done = '1' then
					next_state <= s13;
				end if;
				
			when s13 =>
				if swing_sensor = '1' then
					next_state <= s15;
				elsif state_done = '1' then
					next_state <= s14;
				end if;
				
			when s14 =>
				if swing_sensor = '1' then
					next_state <= s15;
				elsif state_done = '1' then
					next_state <= s15;
				end if;
				
			when s15 =>
				if strike_count = 2 then
					next_strike_count <= 3;
					next_state <= s16;
				else
					next_strike_count <= strike_count + 1;
					next_state <= s2;
				end if;
				
			when s16 =>
				if ready = '1' then
					next_state <= s1;
				end if;
				
			when s17 =>
				if state_done = '1' then
					updated_base := base_count + 1;
					if updated_base > 3 then
						next_base_count <= 4;
						next_state <= s19;
					else
						next_base_count <= updated_base;
						next_state <= s2;
					end if;
				end if;
			
			when s18 =>
				if state_done = '1' then
					updated_base := base_count + 2;
					if updated_base > 3 then
						next_base_count <= 4;
						next_state <= s19;
					else
						next_base_count <= updated_base;
						next_state <= s2;
					end if;
				end if;
			
			when s19 =>
				if ready = '1' then
					next_state <= s1;
				end if;
		end case;
	end process;
	
	process(current_state)
	begin	
	  case current_state is
			when s0  => state <= "00000";
			when s1  => state <= "00001";
			when s2  => state <= "00010";
			when s3  => state <= "00011";
			when s4  => state <= "00100";
			when s5  => state <= "00101";
			when s6  => state <= "00110";
			when s7  => state <= "00111";
			when s8  => state <= "01000";
			when s9  => state <= "01001";
			when s10 => state <= "01010";
			when s11 => state <= "01011";
			when s12 => state <= "01100";
			when s13 => state <= "01101";
			when s14 => state <= "01110";
			when s15 => state <= "01111";
			when s16 => state <= "10000";
			when s17 => state <= "10001";
			when s18 => state <= "10010";
			when s19 => state <= "10011";
		end case;
    end process;
	 
	 current_base <= std_logic_vector(to_unsigned(base_count, 3));
	 strikes <= std_logic_vector(to_unsigned(strike_count, 2));
	 win <= '1' when current_state = s19 else '0';
	 game_over <= '1' when current_state = s16 else '0';

end behavior;