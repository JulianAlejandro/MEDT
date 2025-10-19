library ieee;
use ieee.std_logic_1164.all;

entity MEDTXTRA is
generic(fdc_timer_2_5ms: natural := 250000;
        PLL_ARCH: string :="syn"
         ); 
port(clk:           in     std_logic;
     nRst:          in     std_logic;
     seg:           buffer std_logic_vector(7 downto 0);
     mux_disp:      buffer std_logic_vector(7 downto 0);
     nCS:           buffer std_logic;
     salida_led:    buffer std_logic;
     SDAT:          inout  std_logic;
     SC:            inout  std_logic;
     SDA:           inout  std_logic;
     SCL:           inout  std_logic);          
end entity;

architecture estructural of MEDTXTRA is
--Signals TIMER
  signal tic_2_5ms:     std_logic;
  signal tic_1s:        std_logic;
  signal tic_125ms:     std_logic;

--signals de Periferico_SPI
  signal fin_tx_temp:  std_logic;
  signal dato_temp:    std_logic_vector(15 downto 0);

--signals de Periferico_I2C
  signal we:       std_logic;
  signal rd:       std_logic;
  signal add:      std_logic_vector(1 downto 0);
  signal dato_w:   std_logic_vector(7 downto 0);
  signal dato_r:   std_logic_vector(7 downto 0);

--Signals de procesador de medida
  signal clk_100:     std_logic;
  signal dato_out:    std_logic_vector(15 downto 0);
  signal temp_bcd:    std_logic_vector(15 downto 0);
  signal temp_sig:    std_logic;
  signal C_K:         std_logic;

--Signals Displays
  signal sgn_T:         std_logic;
  signal on_off:        std_logic;
  signal cnt_mod_25:    std_logic_vector(4 downto 0);
  signal tic_200ms:     std_logic;
  signal tic_2_5_a_12_5s: std_logic;
  signal tic_5_a_25s:   std_logic; 
  signal inc_periodo:   std_logic;

begin
  U0: entity work.timer(rtl)
      generic map(fdc_timer_2_5ms => fdc_timer_2_5ms)
      port map(clk          => clk_100,
               nRst         => nRst,   
               tic_2_5ms    => tic_2_5ms,
	       tic_125ms    => tic_125ms,
               tic_1s       => tic_1s,
               cnt_mod_25   =>  cnt_mod_25,
               tic_200ms    =>  tic_200ms,
               tic_2_5_a_12_5s => tic_2_5_a_12_5s,
               tic_5_a_25s => tic_5_a_25s,
               inc_periodo => inc_periodo);

  U1: entity work.periferico_SPI(estructural)
      port map(clk          => clk_100,
               nRst         => nRst,
               ini          => tic_5_a_25s,--añadido
               fin_tx_temp  => fin_tx_temp,
               nCS          => nCS,
               dato_out     => dato_out,
               SDAT         => SDAT,
               SC           => SC,
               tic_2_5ms    => tic_2_5ms);
  U2: entity work.periferico_I2C(estructural)
      port map(clk          => clk_100,
               nRst         => nRst,
               we           => we,
               rd           => rd,
               add          => add,
               dato_in      => dato_w,
               dato_out     => dato_r,
               SDA          => SDA,
	       SCL          => SCL);

  U3: entity work.procesador_medida_T(rtl)
      port map(clk          => clk_100,
               nRst         => nRst,
               tic_125ms    => tic_125ms,
               fin_tx_temp  => fin_tx_temp,
     	       we           => we,
	       rd           => rd,
	       add          => add,
	       dato_r       => dato_r,
	       dato_w       => dato_w,
	       dato_temp    => dato_out,
               temp_BCD     => temp_BCD, 
	       on_off       => on_off, 
               c_k          => c_k,               
               sgn_T        => sgn_T,
               salida_led   => salida_led,
               cnt_mod_25   => cnt_mod_25,
               inc_periodo  => inc_periodo
               );

  U4: entity work.displays(rtl)
      port map(clk         => clk_100,
               nRst        => nRst,
               tic_2_5ms   => tic_2_5ms,
               temp_BCD    => temp_BCD,
               sig_temp    => sgn_T,
               C_K         => C_K,
               on_off      => on_off,
               seg         => seg,
               mux_disp    => mux_disp,
               tic_5_a_25s =>  tic_5_a_25s,
               cnt_mod_25 => cnt_mod_25,
               tic_200ms  => tic_200ms
               );


  sintesis: if PLL_ARCH = "syn" generate
  PLL: entity work.pll_100mhz(syn) port map( 
       inclk0      => clk,
       c0          => clk_100
      );	
  end generate sintesis;

  simulacion: if PLL_ARCH = "sim" generate
  PLL: entity work.pll_100mhz(sim) port map( 
       inclk0      => clk,
       c0          => clk_100
      );	
  end generate simulacion;
  assert(PLL_ARCH="syn" or PLL_ARCH="sim")
  report"No se ha definido ninguna arquitectura para el PLL"
  severity failure;

end estructural;