library ieee;
use ieee.std_logic_1164.all;

entity baseball_integration is
    port (de10_clk: in std_logic;
			 de10_clk_10: in std_logic;
          reset: in std_logic;
          ready: in std_logic;
          vga_hsync: out std_logic;
          vga_vsync: out std_logic;
          vga_red: out std_logic_vector(3 downto 0);
          vga_green: out std_logic_vector(3 downto 0);
          vga_blue: out std_logic_vector(3 downto 0);
			 tx_serial: out std_logic;
			 -- temp
			 current_state: out std_logic_vector(4 downto 0)
          );
end baseball_integration;

architecture behavior of baseball_integration is
    signal clk_game: std_logic;
    signal clk_25: std_logic;
	 signal clk_tx: std_logic;
    signal video_on: std_logic;
    signal pixel_x: std_logic_vector(9 downto 0);
    signal pixel_y: std_logic_vector(9 downto 0);

    signal state_s: std_logic_vector(4 downto 0);
    signal base_s: std_logic_vector(2 downto 0);
    signal strikes_s: std_logic_vector(1 downto 0);
    signal win_s: std_logic;
    signal game_over_s: std_logic;
	 
	 signal swing_sensor_output: std_logic;

	 component frequency is
		 generic (pulse: integer := 25000000);
		 port (fpga_clk: in std_logic;
				 new_clk: out std_logic
				 );
	 end component frequency;

	 component game_logic is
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
	 end component game_logic;

	 component vga_sync is
		  port (clk: in std_logic;
				  reset: in std_logic;
				  hsync: out std_logic;
				  vsync: out std_logic;
				  video_on: out std_logic;
				  pixel_x: out std_logic_vector(9 downto 0);
				  pixel_y: out std_logic_vector(9 downto 0)
				  );
	 end component vga_sync;

	 component vga_renderer is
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
	 end component vga_renderer;
	 
	 component uart_tx is
		port(baud_clk: in  std_logic;
			  tx_data: in  std_logic_vector(11 downto 0);
			  tx_serial: out std_logic
		     );
	 end component uart_tx;
	 
	 component swing_sensor is
		port(clk: in std_logic;
			  reset: in std_logic;
			  digital_output: out std_logic
			  );
	 end component swing_sensor;

begin
	GAME_CLOCK: frequency generic map(2500000) port map(de10_clk, clk_game);
	VGA_CLOCK: frequency generic map(1) port map(de10_clk, clk_25);
	TX_CLOCK: frequency generic map(2604) port map(de10_clk, clk_tx);
	GAME: game_logic generic map(10,10,10) port map(clk_game, reset, not ready, swing_sensor_output, state_s, base_s, strikes_s, win_s, game_over_s);
	SYNC: vga_sync port map(clk_25, reset, vga_hsync, vga_vsync, video_on, pixel_x, pixel_y);
	RENDER: vga_renderer port map(video_on, pixel_x, pixel_y, base_s, strikes_s, win_s, game_over_s, vga_red, vga_green, vga_blue);
	TX: uart_tx port map(clk_tx, state_s & base_s & strikes_s & win_s & game_over_s, tx_serial);
	SWING_S: swing_sensor port map(de10_clk_10, not reset, swing_sensor_output);
	
	current_state <= state_s;
end behavior;
