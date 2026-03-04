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
			if (x >= 40 and x <= 250 and y >= 90 and y <= 150) then
				 red   <= "1111";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Blue Rectangle
			if (x >= 40 and x <= 250 and y >= 160 and y <= 220) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "1111";
			end if;
			-- First Base
			if (abs(x - 530) + abs(y - 200) < 28) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (abs(x - 530) + abs(y - 200) < 20) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Second Base
			if (abs(x - 470) + abs(y - 140) < 28) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (abs(x - 470) + abs(y - 140) < 20) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Third Base
			if (abs(x - 410) + abs(y - 200) < 28) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (abs(x - 410) + abs(y - 200) < 20) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Strike 1
			if (((x - 210)*(x - 210) + (y - 305)*(y - 305)) < 16*16) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;
			
			if (((x - 210)*(x - 210) + (y - 305)*(y - 305)) < 11*11) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Strike 2
			if (((x - 260)*(x - 260) + (y - 305)*(y - 305)) < 16*16) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (((x - 260)*(x - 260) + (y - 305)*(y - 305)) < 11*11) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Strike 3
			if (((x - 310)*(x - 310) + (y - 305)*(y - 305)) < 16*16) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (((x - 310)*(x - 310) + (y - 305)*(y - 305)) < 11*11) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Out
			if (((x - 210)*(x - 210) + (y - 365)*(y - 365)) < 16*16) then
				 red   <= "1111";
				 green <= "1111";
				 blue  <= "1111";
			end if;

			if (((x - 210)*(x - 210) + (y - 365)*(y - 365)) < 11*11) then
				 red   <= "0000";
				 green <= "0000";
				 blue  <= "0000";
			end if;
			-- Fill Base 1
			if (unsigned(current_base) >= 1) then
				if (abs(x - 530) + abs(y - 200) < 20) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Base 2
			if (unsigned(current_base) >= 2) then
				if (abs(x - 470) + abs(y - 140) < 20) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Base 3
			if (unsigned(current_base) >= 3) then
				if (abs(x - 410) + abs(y - 200) < 20) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Strike 1
			if (unsigned(strikes) >= 1) then
				if (((x - 210)*(x - 210) + (y - 305)*(y - 305)) < 11*11) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Strike 2
			if (unsigned(strikes) >= 2) then
				if (((x - 260)*(x - 260) + (y - 305)*(y - 305)) < 11*11) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Strike 3
			if (unsigned(strikes) >= 3) then
				if (((x - 310)*(x - 310) + (y - 305)*(y - 305)) < 11*11) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
			-- Fill Out
			if (game_over = '1') then
				if (((x - 210)*(x - 210) + (y - 365)*(y - 365)) < 11*11) then
					 red   <= "1111";
					 green <= "1111";
					 blue  <= "0000";
				end if;
			end if;
		else
			red   <= "0000";
			green <= "0000";
			blue  <= "0000";
	   end if;
    end process;
end behavior;