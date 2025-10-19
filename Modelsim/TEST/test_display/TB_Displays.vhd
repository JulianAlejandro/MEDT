library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity TB_Displays is
end entity;


architecture test of TB_Displays is
    signal clk               :  std_logic;
    signal nRst              :  std_logic;
    signal tic_2_5ms         :  std_logic;
    signal temp_BCD          :  std_logic_vector(15 downto 0);
    signal sig_temp          :  std_logic;
    signal C_K               :  std_logic;--a 0 grados y a 1 kelvin
    signal on_off            :  std_logic;
  
    signal tic_5_a_25s            :  std_logic;
    signal cnt_mod_25        :  std_logic_vector(4 downto 0);
    signal tic_200ms         :  std_logic;

    signal mux_disp          :  std_logic_vector(7 downto 0);
    signal seg               :  std_logic_vector(7 downto 0);
 
  constant Tclk: time:= 10 ns;
  signal tend: boolean:= false;
  
  begin
    
    dut: entity Work.Displays(rtl)
    port map( clk => clk,
              nRst => nRst,
              tic_2_5ms => tic_2_5ms,
              temp_BCD => temp_BCD,
              sig_temp => sig_temp,
              C_K  => C_K ,
              on_off => on_off,
              mux_disp => mux_disp,
              tic_5_a_25s => tic_5_a_25s,
              tic_200ms => tic_200ms,
              seg => seg,
              cnt_mod_25 => cnt_mod_25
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
    tic_2_5ms <= '0';
    for i in 1 to 25 loop
       wait until clk'event and clk = '1';
    end loop;

    tic_2_5ms <= '1';
    wait until clk'event and clk = '1';

  end process;

process
  begin
    tic_5_a_25s <= '0';
    for i in 1 to 50000 loop
       wait until clk'event and clk = '1';
    end loop;

    tic_5_a_25s <= '1';
    wait until clk'event and clk = '1';

  end process;

process
  begin
    tic_200ms <= '0';
    for i in 1 to 2000 loop
       wait until clk'event and clk = '1';
    end loop;

    tic_200ms <= '1';
    wait until clk'event and clk = '1';

  end process;



              
        process
          begin
       
          nRst <= '0';
          temp_BCD <= X"1200";
          sig_temp <= '0';
          C_K <= '1';
          on_off <= '0';
          cnt_mod_25 <= "00101";
                 
          wait until clk = '1' and clk'event;
              
          nRst <= '1';
         

          wait for Tclk*4*6*10000;

   
          temp_BCD <= X"1315";
          sig_temp <= '0';
          C_K  <= '0';
          on_off <= '0';
          cnt_mod_25 <= "00110";

          wait for Tclk*4*6*10000;

          temp_BCD <= X"0315";
          sig_temp <= '0';
          C_K  <= '0';
          on_off <= '0';
          cnt_mod_25 <= "00111";

          wait for Tclk*4*6*10000;

          temp_BCD <= X"0070";
          sig_temp <= '0';
          C_K  <= '0';
          on_off <= '0';
          cnt_mod_25 <= "01000";

         wait for Tclk*4*6*10000;

          temp_BCD <= X"0175";
          sig_temp <= '1';
          C_K  <= '0';
          on_off <= '0';
          cnt_mod_25 <= "01001";

          wait for Tclk*4*6*10000;

          temp_BCD <= X"0090";
          sig_temp <= '1';
          C_K  <= '0';
          on_off <= '0';
          cnt_mod_25 <= "01010";

          wait for Tclk*4*6*10000;

          temp_BCD <= X"0095";
          sig_temp <= '1';
          C_K  <= '0';
          on_off <= '0';
          cnt_mod_25 <= "01111";
          
          wait for Tclk*4*6*10000;

          temp_BCD <= X"0090";
          sig_temp <= '1';
          C_K  <= '0';
          on_off <= '0';
          cnt_mod_25 <= "10100";

          wait for Tclk*4*6*10000;

          temp_BCD <= X"0090";
          sig_temp <= '1';
          C_K  <= '0';
          on_off <= '0';
          cnt_mod_25 <= "10110";

          wait for Tclk*4*6*10000;

          temp_BCD <= X"0090";
          sig_temp <= '1';
          C_K  <= '0';
          on_off <= '0';
          cnt_mod_25 <= "11001";

          wait for Tclk*4*6*10000;

          temp_BCD <= X"0090";
          sig_temp <= '1';
          C_K  <= '0';
          on_off <= '0';
          cnt_mod_25 <= "10011";

          wait for Tclk*4*6*10000;

          temp_BCD <= X"0090";
          sig_temp <= '1';
          C_K  <= '0';
          on_off <= '0';
          cnt_mod_25 <= "10010";
--
          wait for Tclk*4*6;
          wait for 30*50000*Tclk;
          wait until clk = '1' and clk'event;
          tend <= true;
        end process;
      end test;
        
          