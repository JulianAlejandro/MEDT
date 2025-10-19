library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity TB_prueba_pulsador is
end entity;


architecture test of TB_prueba_pulsador is
    signal clk               :  std_logic;
    signal nRst              :  std_logic;
    signal tic_125ms         :  std_logic;
  
    signal sens_cap_filtrado     :  std_logic;
   
    signal pulso_corto            :  std_logic;

    signal tic_4seg            :  std_logic;

 
  constant Tclk: time:= 10 ns;
  signal tend: boolean:= false;
  
  begin
    
    dut: entity Work.prueba_pulsador(rtl)
    port map( clk => clk,
              nRst => nRst,
              tic_125ms => tic_125ms,
              pulso_corto=> pulso_corto,
              sens_cap_filtrado => sens_cap_filtrado,
              tic_4seg => tic_4seg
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
    tic_125ms <= '0';
    for i in 1 to 3 loop
       wait until clk'event and clk = '1';
    end loop;

    tic_125ms <= '1';
    wait until clk'event and clk = '1';

  end process;


              
        process
          begin
       
          nRst <= '0';
          sens_cap_filtrado <= '0';
          wait until clk = '1' and clk'event;
           nRst <= '1';
          wait for 50*32*Tclk;     
          wait until clk = '1' and clk'event;
            sens_cap_filtrado <= '1';  
          wait for 20*32*Tclk;
            sens_cap_filtrado <= '0';
          wait for 100*32*Tclk;
            sens_cap_filtrado <= '1';

           wait for 5*32*Tclk;
            sens_cap_filtrado <= '0';
           wait for 50*32*Tclk;
            sens_cap_filtrado <= '1';
           wait for 1*32*Tclk;
           sens_cap_filtrado <= '0';
           wait for 10*32*Tclk;
           sens_cap_filtrado <= '1';
           wait for 5*32*Tclk;
           sens_cap_filtrado <= '0';
           wait for 15*32*Tclk;
           sens_cap_filtrado <= '1';
           wait for 155*32*Tclk;
           sens_cap_filtrado <= '0';
           wait for 15*32*Tclk;
           sens_cap_filtrado <= '1';
           wait for 5*32*Tclk;
           sens_cap_filtrado <= '0';
           wait for 20*32*Tclk;
       
          wait until clk = '1' and clk'event;
          tend <= true;
        end process;
      end test;
        