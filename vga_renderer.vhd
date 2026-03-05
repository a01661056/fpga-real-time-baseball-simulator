library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_renderer is
    port (video_on: in std_logic;
			 pixel_x: in std_logic_vector(9 downto 0);
			 pixel_y: in std_logic_vector(9 downto 0);
			 current_base: in  std_logic_vector(2 downto 0);
          strikes: in  std_logic_vector(1 downto 0);
          win: in  std_logic;
          game_over: in  std_logic;
          red: out std_logic_vector(3 downto 0);
          green: out std_logic_vector(3 downto 0);
          blue: out std_logic_vector(3 downto 0)
			);
end vga_renderer;

architecture behavior of vga_renderer is
	signal x: integer range 0 to 1023;
   signal y: integer range 0 to 1023;
begin
	x <= to_integer(unsigned(pixel_x));
	y <= to_integer(unsigned(pixel_y));
	process(video_on, x, y, current_base, strikes, win, game_over)
	begin
	   if video_on = '1' then
			-- Background
			red   <= "0000";
			green <= "0000";
			blue  <= "0000";
			-- Red Rectangle
			if (x >= 0 and x <= 320 and y >= 0 and y <= 150) then
				 red   <= "1111";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Blue Rectangle
			if (x >= 0 and x <= 320 and y >= 151 and y <= 300) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "1111";
			end if;
			-- First Base
			if (abs(x - 560) + abs(y - 210) < 60) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (abs(x - 560) + abs(y - 210) < 52) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Second Base
			if (abs(x - 480) + abs(y - 110) < 60) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (abs(x - 480) + abs(y - 110) < 52) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Third Base
			if (abs(x - 400) + abs(y - 210) < 60) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (abs(x - 400) + abs(y - 210) < 52) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Strike 1
			if (((x - 250)*(x - 250) + (y - 360)*(y - 360)) < 25*25) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;
			
			if (((x - 250)*(x - 250) + (y - 360)*(y - 360)) < 20*20) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Strike 2
			if (((x - 325)*(x - 325) + (y - 360)*(y - 360)) < 25*25) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (((x - 325)*(x - 325) + (y - 360)*(y - 360)) < 20*20) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Strike 3
			if (((x - 400)*(x - 400) + (y - 360)*(y - 360)) < 25*25) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (((x - 400)*(x - 400) + (y - 360)*(y - 360)) < 20*20) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Out
			if (((x - 250)*(x - 250) + (y - 435)*(y - 435)) < 25*25) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (((x - 250)*(x - 250) + (y - 435)*(y - 435)) < 20*20) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Fill Base 1
			if (unsigned(current_base) = 1) then
				if (abs(x - 560) + abs(y - 210) < 52) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Base 2
			if (unsigned(current_base) = 2) then
				if (abs(x - 480) + abs(y - 110) < 52) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Base 3
			if (unsigned(current_base) = 3) then
				if (abs(x - 400) + abs(y - 210) < 52) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Strike 1
			if (unsigned(strikes) >= 1) then
				if (((x - 250)*(x - 250) + (y - 360)*(y - 360)) < 20*20) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Strike 2
			if (unsigned(strikes) >= 2) then
				if (((x - 325)*(x - 325) + (y - 360)*(y - 360)) < 20*20) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Strike 3
			if (unsigned(strikes) >= 3) then
				if (((x - 400)*(x - 400) + (y - 360)*(y - 360)) < 20*20) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Out
			if (game_over = '1') then
				if (((x - 250)*(x - 250) + (y - 435)*(y - 435)) < 20*20) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Neutral Case
			if (win = '0' and game_over = '0') then
				-- DE10
				if (x >= 281 and x <= 304 and y >= 72 and y <= 76) then
					red   <= "1111";
					green <= "1111";
					blue  <= "1111";
				end if;
				-- CHIPS
				if (x >= 281 and x <= 304 and y >= 222 and y <= 226) then
					red   <= "1111";
					green <= "1111";
					blue  <= "1111";
				end if;
			end if;
			-- Chips W Case
			if (win = '1') then
				-- FPGA 'L'
				if ((x >= 281 and x <= 285 and y >= 58 and y <= 92) or
					 (x >= 281 and x <= 304 and y >= 88 and y <= 92)) then
					red   <= "1111";
					green <= "1111";
					blue  <= "1111";
				end if;
				-- CHIPS 'W'
				if ((x >= 281 and x <= 285 and y >= 208 and y <= 242) or
					 (x >= 299 and x <= 303 and y >= 208 and y <= 242) or
					 (x >= 287 and x <= 291 and y >= 226 and y <= 242) or
					 (x >= 293 and x <= 297 and y >= 226 and y <= 242)) then
					red   <= "1111";
					green <= "1111";
					blue  <= "1111";
				end if;
			end if;
			-- Chips L Case
			if (game_over = '1') then
				-- FPGA 'W'
				if ((x >= 281 and x <= 285 and y >= 58 and y <= 92) or
					 (x >= 299 and x <= 303 and y >= 58 and y <= 92) or
					 (x >= 287 and x <= 291 and y >= 76 and y <= 92) or
					 (x >= 293 and x <= 297 and y >= 76 and y <= 92)) then
					red   <= "1111";
					green <= "1111";
					blue  <= "1111";
				end if;
				-- CHIPS 'L'
				if ((x >= 281 and x <= 285 and y >= 208 and y <= 242) or
					 (x >= 281 and x <= 304 and y >= 238 and y <= 242)) then
					red   <= "1111";
					green <= "1111";
					blue  <= "1111";
				end if;
			end if;
			-- S:
			if ((x >= 160 and x <= 185 and y >= 345 and y <= 349) or
				 (x >= 160 and x <= 164 and y >= 345 and y <= 360) or
				 (x >= 160 and x <= 185 and y >= 358 and y <= 362) or
				 (x >= 181 and x <= 185 and y >= 358 and y <= 375) or
				 (x >= 160 and x <= 185 and y >= 371 and y <= 375) or
				 (x >= 192 and x <= 196 and y >= 352 and y <= 356) or
				 (x >= 192 and x <= 196 and y >= 366 and y <= 370)) then
				red   <= "1111";
				green <= "1111";
				blue  <= "1111";
			end if;
			-- O:
			if ((x >= 160 and x <= 164 and y >= 420 and y <= 450) or
				 (x >= 181 and x <= 185 and y >= 420 and y <= 450) or
				 (x >= 160 and x <= 185 and y >= 420 and y <= 424) or
				 (x >= 160 and x <= 185 and y >= 446 and y <= 450) or
				 (x >= 192 and x <= 196 and y >= 428 and y <= 432) or
				 (x >= 192 and x <= 196 and y >= 442 and y <= 446)) then
				red   <= "1111";
				green <= "1111";
				blue  <= "1111";
			end if;
			-- F
			if ((x >= 25 and x <= 31 and y >= 55 and y <= 105) or
				 (x >= 25 and x <= 57 and y >= 55 and y <= 61) or
				 (x >= 25 and x <= 51 and y >= 76 and y <= 82)) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- P
			if ((x >= 69 and x <= 75 and y >= 55 and y <= 105) or
				 (x >= 69 and x <= 101 and y >= 55 and y <= 61) or
				 (x >= 69 and x <= 101 and y >= 76 and y <= 82) or
				 (x >= 95 and x <= 101 and y >= 55 and y <= 82)) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- G
			if ((x >= 113 and x <= 143 and y >= 55 and y <= 61) or
				 (x >= 113 and x <= 119 and y >= 55 and y <= 105) or
				 (x >= 113 and x <= 143 and y >= 99 and y <= 105) or
				 (x >= 137 and x <= 143 and y >= 76 and y <= 105) or
				 (x >= 131 and x <= 143 and y >= 76 and y <= 82)) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- A
			if ((x >= 155 and x <= 161 and y >= 55 and y <= 105) or
				 (x >= 179 and x <= 185 and y >= 55 and y <= 105) or
				 (x >= 155 and x <= 185 and y >= 55 and y <= 61) or
				 (x >= 155 and x <= 185 and y >= 76 and y <= 82)) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- '
			if (x >= 197 and x <= 201 and y >= 55 and y <= 67) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- S
			if ((x >= 213 and x <= 243 and y >= 55 and y <= 61) or
				 (x >= 213 and x <= 219 and y >= 55 and y <= 76) or
				 (x >= 213 and x <= 243 and y >= 76 and y <= 82) or
				 (x >= 237 and x <= 243 and y >= 82 and y <= 105) or
				 (x >= 213 and x <= 243 and y >= 99 and y <= 105)) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- C
			if ((x >= 25 and x <= 55 and y >= 205 and y <= 211) or
				 (x >= 25 and x <= 31 and y >= 205 and y <= 255) or
				 (x >= 25 and x <= 55 and y >= 249 and y <= 255)) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- H
			if ((x >= 69 and x <= 75 and y >= 205 and y <= 255) or
				 (x >= 95 and x <= 101 and y >= 205 and y <= 255) or
				 (x >= 69 and x <= 101 and y >= 226 and y <= 232)) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- I
			if ((x >= 113 and x <= 143 and y >= 205 and y <= 211) or
				 (x >= 125 and x <= 131 and y >= 205 and y <= 255) or
				 (x >= 113 and x <= 143 and y >= 249 and y <= 255)) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- P
			if ((x >= 155 and x <= 161 and y >= 205 and y <= 255) or
				 (x >= 155 and x <= 185 and y >= 205 and y <= 211) or
				 (x >= 155 and x <= 185 and y >= 226 and y <= 232) or
				 (x >= 179 and x <= 185 and y >= 205 and y <= 232)) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- '
			if (x >= 197 and x <= 201 and y >= 205 and y <= 217) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- S
			if ((x >= 213 and x <= 243 and y >= 205 and y <= 211) or
				 (x >= 213 and x <= 219 and y >= 205 and y <= 226) or
				 (x >= 213 and x <= 243 and y >= 226 and y <= 232) or
				 (x >= 237 and x <= 243 and y >= 232 and y <= 255) or
				 (x >= 213 and x <= 243 and y >= 249 and y <= 255)) then
				red <= "1111"; green <= "1111"; blue <= "1111";
			end if;
			-- Vertical Separator
			if (x >= 260 and x <= 263 and y >= 0 and y <= 300) then
				red   <= "1111";
				green <= "1111";
				blue  <= "1111";
			end if;
			-- Scorebug Right Outline
			if (x >= 318 and x <= 321 and y >= 0 and y <= 300) then
				red   <= "1111";
				green <= "1111";
				blue  <= "1111";
			end if;
			-- Scorebug Left Outline
			if (x >= 0 and x <= 3 and y >= 0 and y <= 300) then
				red   <= "1111";
				green <= "1111";
				blue  <= "1111";
			end if;
			-- Horizontal Separator
			if (x >= 0 and x <= 320 and y >= 148 and y <= 151) then
				red   <= "1111";
				green <= "1111";
				blue  <= "1111";
			end if;
			-- Scorebug Top Outline
			if (x >= 0 and x <= 320 and y >= 0 and y <= 3) then
				red   <= "1111";
				green <= "1111";
				blue  <= "1111";
			end if;
			-- Scorebug Bottom Outline
			if (x >= 0 and x <= 320 and y >= 298 and y <= 301) then
				red   <= "1111";
				green <= "1111";
				blue  <= "1111";
			end if;
		else
			red   <= "0000";
			green <= "0000";
			blue  <= "0000";
	   end if;
    end process;
end behavior;