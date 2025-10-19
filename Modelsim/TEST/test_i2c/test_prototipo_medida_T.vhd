--    Designer: DTE
--    Versión: 1.0
--    Fecha: 28-11-2016 


library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

use work.pack_agente_slave_i2c.all;

entity test_prototipo_medida_T is
end entity;

architecture test of test_prototipo_medida_T is
  signal clk:         std_logic;
  signal nRst:        std_logic;
  signal seg:         std_logic_vector(6 downto 0);
  signal mux_disp:    std_logic_vector(4 downto 0);
  signal SDA:         std_logic;                    
  signal SCL:         std_logic;
  signal dato_temp:   std_logic_vector(15 downto 0);
  signal fin_tx_temp: std_logic;     
       


  signal transfer_i2c:     t_transfer_i2c;
  signal put_transfer_i2c: std_logic;       

  constant Tclk:   time := 10 ns; 

  constant add_i2c: std_logic_vector(6 downto 0) := "0110111";


begin
  dut: entity work.MEDTSCAP_sim(estructural)
       generic map(fdc_timer_2_5ms   => 400,  -- Factor de escala
		   PLL_ARCH	     => "sim")              
       port map(clk         => clk,
                nRst        => nRst,
                dato_temp   => dato_temp,
	        fin_tx_temp => fin_tx_temp,
                seg         => seg,
                mux_disp    => mux_disp,
                SDA         => SDA,
                SCL         => SCL);

  SDA <= 'H';  --Pull-ups
  SCL <= 'H';

  U0_sim: entity work.driver_clk_nRst(sim)
          generic map(Tclk => Tclk)
          port map(clk  => clk,
                   nRst => nRst);

  U1_slv: entity work.agente_slave_i2c(sim_struct)
          generic map(config_item => (slave_id => inespecifico, add => add_i2c),
		      NNACKs      => 1) 
          port map(nRst             => nRst,
                   SCL              => SCL,
                   SDA              => SDA,
                   transfer_i2c     => transfer_i2c,
                   put_transfer_i2c => put_transfer_i2c);   

  U2_mon: entity work.monitor_bus_i2c(sim)
          port map(SCL => SCL,
                   SDA => SDA); 

  -- Secuencia de test
  process
  begin

  fin_tx_temp <= '0';
  dato_temp <= X"0000";
  wait for 200*Tclk;
  wait until clk'event and clk = '1';

  fin_tx_temp <= '1';
  dato_temp <= X"4B03";
  wait until clk'event and clk = '1';
  fin_tx_temp <= '0';
  wait until clk'event and clk = '1';
  wait for 300000*Tclk;
  wait until clk'event and clk = '1';

  fin_tx_temp <= '1';
  dato_temp <= X"3E83";
  wait until clk'event and clk = '1';
  fin_tx_temp <= '0';
  wait until clk'event and clk = '1';
  wait for 300000*Tclk;
  wait until clk'event and clk = '1';

  fin_tx_temp <= '1';
  dato_temp <= X"0C83";
  wait until clk'event and clk = '1';
  fin_tx_temp <= '0';
  wait until clk'event and clk = '1';
  wait for 300000*Tclk;
  wait until clk'event and clk = '1';

  fin_tx_temp <= '1';
  dato_temp <= X"0003";
  wait until clk'event and clk = '1';
  fin_tx_temp <= '0';
  wait until clk'event and clk = '1';
  wait for 300000*Tclk;
  wait until clk'event and clk = '1';

  fin_tx_temp <= '1';
  dato_temp <= X"F383";
  wait until clk'event and clk = '1';
  fin_tx_temp <= '0';
  wait until clk'event and clk = '1';
  wait for 300000*Tclk;
  wait until clk'event and clk = '1';

  fin_tx_temp <= '1';
  dato_temp <= X"EC03";
  wait until clk'event and clk = '1';
  fin_tx_temp <= '0';
  wait until clk'event and clk = '1';
  wait for 300000*Tclk;
  wait until clk'event and clk = '1';


  end process;

end test;
