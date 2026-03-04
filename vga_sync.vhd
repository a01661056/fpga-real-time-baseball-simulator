library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_sync is
    port (clk: in std_logic;
          reset: in std_logic;
          hsync: out std_logic;
          vsync: out std_logic;
          video_on: out std_logic;
          pixel_x: out std_logic_vector(9 downto 0);
          pixel_y: out std_logic_vector(9 downto 0)
			 );
end vga_sync;

architecture behavior of vga_sync is
    signal h_count: integer range 0 to 799 := 0;
    signal v_count: integer range 0 to 524 := 0;
begin
    process(clk, reset)
    begin
        if reset = '0' then
            h_count <= 0;
            v_count <= 0;
        elsif rising_edge(clk) then
            if h_count = 799 then
                h_count <= 0;
                if v_count = 524 then
                    v_count <= 0;
                else
                    v_count <= v_count + 1;
                end if;
            else
                h_count <= h_count + 1;
            end if;
        end if;
    end process;

    hsync <= '0' when (h_count >= 656 and h_count <= 751) else '1';
    vsync <= '0' when (v_count >= 490 and v_count <= 491) else '1';

    video_on <= '1' when (h_count < 640 and v_count < 480) else '0';

    pixel_x <= std_logic_vector(to_unsigned(h_count, 10));
    pixel_y <= std_logic_vector(to_unsigned(v_count, 10));
end behavior;
