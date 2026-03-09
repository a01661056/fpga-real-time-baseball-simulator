library ieee;
use ieee.std_logic_1164.all;

entity uart_tx is
  port(baud_clk: in  std_logic;
       tx_data: in  std_logic_vector(11 downto 0);
       tx_serial: out std_logic
		 );
end uart_tx;

architecture behavior of uart_tx is

  type tx_state_FSM is (TX_IDLE, TX_START, TX_START2,
								TX_BIT0, TX_BIT1, TX_BIT2, TX_BIT3, TX_BIT4, TX_BIT5, TX_BIT6, TX_BIT7,
								TX_BIT8, TX_BIT9, TX_BIT10, TX_BIT11, TX_BIT12, TX_BIT13, TX_BIT14, TX_BIT15,
								TX_STOP
								);

  signal tx_state: tx_state_FSM := TX_IDLE;
  signal tx_data_latched: std_logic_vector(11 downto 0) := (others => '0');
  signal send_sync: std_logic := '1';
  signal tail_latched : std_logic_vector(3 downto 0) := "0000";

begin
  process(baud_clk)
  begin
    if rising_edge(baud_clk) then
      case tx_state is
		
        when TX_IDLE =>
			 if send_sync = '1' then
				 tx_data_latched <= "111111111111";
				 tail_latched <= "0000";
				 send_sync <= '0';
          else
             tx_data_latched <= tx_data;
				 tail_latched <= "1010";
             send_sync <= '1';
          end if;
          tx_state <= TX_START;

        when TX_START =>
          tx_state <= TX_BIT0;

        when TX_BIT0 =>
          tx_state <= TX_BIT1;

        when TX_BIT1 =>
          tx_state <= TX_BIT2;

        when TX_BIT2 =>
          tx_state <= TX_BIT3;

        when TX_BIT3 =>
          tx_state <= TX_BIT4;

        when TX_BIT4 =>
          tx_state <= TX_BIT5;

        when TX_BIT5 =>
          tx_state <= TX_BIT6;

        when TX_BIT6 =>
          tx_state <= TX_BIT7;

        when TX_BIT7 =>
          tx_state <= TX_STOP;

        when TX_STOP =>
          tx_state <= TX_START2;
			 
		  when TX_START2 =>
          tx_state <= TX_BIT8;
			 
		  when TX_BIT8 =>
          tx_state <= TX_BIT9;

        when TX_BIT9 =>
          tx_state <= TX_BIT10;

        when TX_BIT10 =>
          tx_state <= TX_BIT11;

        when TX_BIT11 =>
          tx_state <= TX_BIT12;

        when TX_BIT12 =>
          tx_state <= TX_BIT13;

        when TX_BIT13 =>
          tx_state <= TX_BIT14;

        when TX_BIT14 =>
          tx_state <= TX_BIT15;

        when TX_BIT15 =>
          tx_state <= TX_IDLE;
			 
        when others =>
          tx_state <= TX_IDLE;
      end case;
    end if;
  end process;

  tx_serial <=
    '1' when tx_state = TX_IDLE  else
    '0' when (tx_state = TX_START or tx_state = TX_START2) else
    tx_data_latched(0) when tx_state = TX_BIT0 else
    tx_data_latched(1) when tx_state = TX_BIT1 else
    tx_data_latched(2) when tx_state = TX_BIT2 else
    tx_data_latched(3) when tx_state = TX_BIT3 else
    tx_data_latched(4) when tx_state = TX_BIT4 else
    tx_data_latched(5) when tx_state = TX_BIT5 else
    tx_data_latched(6) when tx_state = TX_BIT6 else
    tx_data_latched(7) when tx_state = TX_BIT7 else
	 tx_data_latched(8) when tx_state = TX_BIT8 else
	 tx_data_latched(9) when tx_state = TX_BIT9 else
	 tx_data_latched(10) when tx_state = TX_BIT10 else
	 tx_data_latched(11) when tx_state = TX_BIT11 else
	 tail_latched(0) when tx_state = TX_BIT12 else
	 tail_latched(1) when tx_state = TX_BIT13 else
	 tail_latched(2) when tx_state = TX_BIT14 else
	 tail_latched(3) when tx_state = TX_BIT15 else
    '1';

end behavior;