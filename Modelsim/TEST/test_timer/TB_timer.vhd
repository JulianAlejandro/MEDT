library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity TB_timer is
end entity;


architecture test of TB_timer is
     signal clk         : std_logic;
     signal nRst        : std_logic;
     signal cnt_mod_25  : std_logic_vector(4 downto 0);
     signal tic_2_5ms   : std_logic;
     signal tic_1s      : std_logic;
     signal tic_125ms   : std_logic;
     signal tic_2_5_a_12_5s    : std_logic;
     signal tic_200ms   : std_logic;
     signal tic_5_a_25s      : std_logic;
     signal inc_periodo : std_logic;
 
  constant Tclk: time:= 10 ns;
  signal tend: boolean:= false;
  
  begin
    
    dut: entity Work.timer(rtl)
    generic map( fdc_timer_2_5ms  =>25 )
    port map( clk => clk,
              nRst => nRst,
              tic_2_5ms => tic_2_5ms,
              tic_1s => tic_1s,
              tic_125ms => tic_125ms,
              tic_2_5_a_12_5s => tic_2_5_a_12_5s,
              tic_200ms => tic_200ms,
              tic_5_a_25s => tic_5_a_25s,
              cnt_mod_25 => cnt_mod_25,  
              inc_periodo => inc_periodo          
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
       
          nRst <= '0';
          cnt_mod_25 <= "00000";
          inc_periodo <= '0';
                 
          wait until clk = '1' and clk'event;
         
          wait until clk = '1' and clk'event;
          nRst <= '1';
 cnt_mod_25 <= "00101";   
 inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  
    
        wait for 200000*6*Tclk/5;
cnt_mod_25 <= "00110";--5
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0'; 
 
         wait for 200000*6*Tclk/5;
cnt_mod_25 <= "00111";--6
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';
  
         wait for 200000*6*Tclk/5;
cnt_mod_25 <= "01000";--7
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk/5;
cnt_mod_25 <= "01001";--8
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk/5;
cnt_mod_25 <= "01010";--9
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk/5;
cnt_mod_25 <= "01011";--10
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk/5;
cnt_mod_25 <= "01100";--11
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk/5;
cnt_mod_25 <= "01101";--12
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk/5;
cnt_mod_25 <= "01110";--13
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk/5;
cnt_mod_25 <= "01111";--14
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk/5;
cnt_mod_25 <= "10000";--15
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk/5;
cnt_mod_25 <= "10001";--16
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk;
cnt_mod_25 <= "10010";--17
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk;
cnt_mod_25 <= "10011";--18
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk;
cnt_mod_25 <= "10100";--19
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk;
cnt_mod_25 <= "10101";--20
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk;
cnt_mod_25 <= "10110";--21
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk;
cnt_mod_25 <= "10111";--22
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk;
cnt_mod_25 <= "11000";--23
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk;
cnt_mod_25 <= "11001";--24
inc_periodo <= '1'; 
 wait until clk = '1' and clk'event;
 inc_periodo <= '0';  

         wait for 200000*6*Tclk;
     
          wait until clk = '1' and clk'event;
          tend <= true;
        end process;
      end test;
        
          
