library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity game_logic is
	generic (approach_ticks: integer := 100;
				hit_ticks: integer := 100;
				anim_ticks: integer := 100
				);
	port (clk: in std_logic;
			reset: in std_logic;
			ready: in std_logic;
			swing_sensor: in std_logic;
			state: out std_logic_vector(4 downto 0);
			current_base: out std_logic_vector(2 downto 0);
			strikes: out std_logic_vector(1 downto 0);
			win: out std_logic;
			game_over: out std_logic
			);
end game_logic;

architecture behavior of game_logic is
	type state_t is (s0,s1,s2,s3,s4,s5,s6,s7,s8,s9,s10,s11,s12,s13,s14,s15,
						  s16,s17,s18,s19,s20,s21,s22, s23, s24, s25, s26, s27, s28, s29, s30, s31);
	
	signal current_state: state_t := s0;
	signal next_state: state_t := s0;
	signal base_count: integer range 0 to 4 := 0;
	signal next_base_count: integer range 0 to 4 := 0;
	signal strike_count: integer range 0 to 3 := 0;
	signal next_strike_count: integer range 0 to 3 := 0;
	signal tick_counter: integer range 0 to 1000 := 0;
	signal state_done: std_logic;
	
begin
	
	process(current_state, tick_counter)
	begin
		state_done <= '0';
		
		case current_state is
			when s2 | s3 | s4 | s5 | s6 | s7 | s8 | s9 | s10 | s11 | s21 | s22 =>
				if tick_counter >= approach_ticks - 1 then
					state_done <= '1';
				end if;
			
			when s12 | s13 | s14 | s15 | s16 | s17 | s18 | s19 | s20 =>
				if tick_counter >= hit_ticks - 1 then
					state_done <= '1';
				end if;
			
			when s25 | s26 | s27 | s28 | s29 | s31 =>
				if tick_counter >= anim_ticks - 1 then
					state_done <= '1';
				end if;
			
			when others =>
				state_done <= '1';
		end case;
	end process;
	
	process(clk, reset)
	begin
		if reset = '0' then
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
					when s2 | s3 | s4 | s5 | s6 | s7 | s8 | s9 | s10 | s11 | s21 | s22 =>
						if tick_counter < approach_ticks - 1 then
							tick_counter <= tick_counter + 1;
						end if;
						
					when s12 | s13 | s14 | s15 | s16 | s17 | s18 | s19 | s20 =>
						if tick_counter < hit_ticks - 1 then
							tick_counter <= tick_counter + 1;
						end if;
			
					when s25 | s26 | s27 | s28 | s29 | s31 =>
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
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s3;
				end if;
				
			when s3 =>
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s4;
				end if;
			
			when s4 =>
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s5;
				end if;
				
			when s5 =>
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s6;
				end if;
				
			when s6 =>
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s7;
				end if;
				
			when s7 =>
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s8;
				end if;
				
			when s8 =>
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s9;
				end if;
				
			when s9 =>
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s10;
				end if;
				
			when s10 =>
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s11;
				end if;
				
			when s11 =>
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s12;
				end if;
				
			when s12 =>
				if swing_sensor = '0' then
					next_state <= s28;
				elsif state_done = '1' then
					next_state <= s13;
				end if;
				
			when s13 =>
				if swing_sensor = '0' then
					next_state <= s29;
				elsif state_done = '1' then
					next_state <= s14;
				end if;

			when s14 =>
				if swing_sensor = '0' then
					next_state <= s25;
				elsif state_done = '1' then
					next_state <= s15;
				end if;

			when s15 =>
				if swing_sensor = '0' then
					next_state <= s26;
				elsif state_done = '1' then
					next_state <= s16;
				end if;				

			when s16 =>
				if swing_sensor = '0' then
					next_state <= s27;
				elsif state_done = '1' then
					next_state <= s17;
				end if;	

			when s17 =>
				if swing_sensor = '0' then
					next_state <= s26;
				elsif state_done = '1' then
					next_state <= s18;
				end if;

			when s18 =>
				if swing_sensor = '0' then
					next_state <= s25;
				elsif state_done = '1' then
					next_state <= s19;
				end if;
				
			when s19 =>
				if swing_sensor = '0' then
					next_state <= s29;
				elsif state_done = '1' then
					next_state <= s20;
				end if;
				
			when s20 =>
				if swing_sensor = '0' then
					next_state <= s28;
				elsif state_done = '1' then
					next_state <= s21;
				end if;
				
			when s21 =>
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s22;
				end if;

			when s22 =>
				if swing_sensor = '0' then
					next_state <= s23;
				elsif state_done = '1' then
					next_state <= s23;
				end if;
				
			when s23 =>
				if strike_count = 2 then
					next_strike_count <= 3;
					next_state <= s24;
				else
					next_strike_count <= strike_count + 1;
					next_state <= s31;
				end if;
				
			when s24 =>
				if ready = '1' then
					next_state <= s1;
				end if;
				
			when s25 =>
				if state_done = '1' then
					updated_base := base_count + 1;
					if updated_base > 3 then
						next_base_count <= 4;
						next_state <= s30;
					else
						next_base_count <= updated_base;
						next_state <= s2;
					end if;
				end if;
			
			when s26 =>
				if state_done = '1' then
					updated_base := base_count + 2;
					if updated_base > 3 then
						next_base_count <= 4;
						next_state <= s30;
					else
						next_base_count <= updated_base;
						next_state <= s2;
					end if;
				end if;
				
			when s27 =>
				if state_done = '1' then
					next_state <= s30;
				end if;
			
			when s28 =>
				if state_done = '1' then
					next_state <= s24;
				end if;
				
			when s29 =>
				if state_done = '1' then
						if strike_count < 2 then
							next_strike_count <= strike_count + 1;
						end if;
					next_state <= s2;
				end if;
				
			when s30 =>
				if ready = '1' then
					next_state <= s1;
				end if;
			
			when s31 =>
				if state_done = '1' then
					next_state <= s2;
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
			when s20 => state <= "10100";
			when s21 => state <= "10101";
			when s22 => state <= "10110";
			when s23 => state <= "10111";
			when s24 => state <= "11000";
			when s25 => state <= "11001";
			when s26 => state <= "11010";
			when s27 => state <= "11011";
			when s28 => state <= "11100";
			when s29 => state <= "11101";
			when s30 => state <= "11110";
			when s31 => state <= "11111";
		end case;
    end process;
	 
	 current_base <= std_logic_vector(to_unsigned(base_count, 3));
	 strikes <= std_logic_vector(to_unsigned(strike_count, 2));
	 win <= '1' when current_state = s30 else '0';
	 game_over <= '1' when current_state = s24 else '0';

end behavior;