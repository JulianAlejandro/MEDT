
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity TB_procesador_medida is
end entity;


architecture test of TB_procesador_medida is
       signal clk:            std_logic;
       signal nRst:           std_logic;

     -- Temporizacion
        signal tic_1s:          std_logic;
     
     -- Interfaz periferico I2C
       signal  dato_r:           std_logic_vector(15 downto 0);
	
	signal fin_tx_temp:  	 std_logic;

        signal temp_BCD:      std_logic_vector(15 downto 0);
	signal C_K:         std_logic;
        signal  sgn_T:       std_logic;
 
  constant Tclk: time:= 10 ns;
  signal tend: boolean:= false;
  
  begin
    
    dut: entity Work.procesador_medida_T(rtl)
    port map( clk => clk,
              nRst => nRst,
              tic_1s => tic_1s,
              dato_r => dato_r,
              fin_tx_temp => fin_tx_temp, 
              temp_BCD => temp_BCD,
              C_K => C_K,
              sgn_T => sgn_T
);
            
            process
              begin
                clk <= '0';
                wait for Tclk/2;
                clk <= '1';
                wait for Tclk/2;
                if tend = true then
                  wait;
                end if;
              end process;

 process
  begin
    tic_1s <= '0';
    for i in 1 to 15 loop
       wait until clk'event and clk = '1';
    end loop;

    tic_1s <= '1';
    wait until clk'event and clk = '1';

  end process;
              
        process
          begin
       
          nRst <= '0';
          dato_r <= X"0000";
          fin_tx_temp <= '0';
                 
          wait until clk = '1' and clk'event;
          wait until clk = '1' and clk'event;
          nRst <= '1';
          
          wait until clk = '1' and clk'event;
-------------
          wait for 20*tclk;
          dato_r <= X"4B03";
          fin_tx_temp <= '1';
          wait until clk = '1' and clk'event;
          wait until clk = '1' and clk'event;
          fin_tx_temp <= '0';
          dato_r <= X"0000";

          wait for 20*tclk;
          fin_tx_temp <= '1';
          dato_r <= X"3E83";
          wait until clk = '1' and clk'event;
          wait until clk = '1' and clk'event;
          fin_tx_temp <= '0';
          dato_r <= X"0000";

          wait for 20*tclk;
          fin_tx_temp <= '1';
          dato_r <= X"FFFF";
          wait until clk = '1' and clk'event;
          wait until clk = '1' and clk'event;
          fin_tx_temp <= '0';
          dato_r <= X"0000";

          wait for 20*tclk;
          fin_tx_temp <= '1';
          dato_r <= X"0007";
          wait until clk = '1' and clk'event;
          wait until clk = '1' and clk'event;
          fin_tx_temp <= '0';
          dato_r <= X"0000";

wait for 20*tclk;
          fin_tx_temp <= '1';
          dato_r <= X"0003";
          wait until clk = '1' and clk'event;
          wait until clk = '1' and clk'event;
          fin_tx_temp <= '0';
          dato_r <= X"0000";


wait for 20*tclk;
          fin_tx_temp <= '1';
          dato_r <= X"3333";
          wait until clk = '1' and clk'event;
          wait until clk = '1' and clk'event;
          fin_tx_temp <= '0';
          dato_r <= X"0000";


wait for 20*tclk;
          fin_tx_temp <= '1';
          dato_r <= X"74ff";
          wait until clk = '1' and clk'event;
          wait until clk = '1' and clk'event;
          fin_tx_temp <= '0';
          dato_r <= X"0000";

          wait for 20*Tclk;
     
         
       
          wait until clk = '1' and clk'event;
          tend <= true;
        end process;
      end test;