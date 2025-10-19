
--MODIFICADO PARA TIMER DE 125 ms 


library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity timer is
generic(fdc_timer_2_5ms: natural := 250000
         ); 
port(clk            : in     std_logic;
     nRst           : in     std_logic;
     cnt_mod_25     : in    std_logic_vector(4 downto 0);
     tic_2_5ms      : buffer std_logic;
     tic_1s         : buffer std_logic;
     tic_125ms      : buffer std_logic;
     tic_2_5_a_12_5s: buffer  std_logic;
     tic_5_a_25s    : buffer std_logic;
     tic_200ms      : buffer std_logic;
     inc_periodo    : in std_logic);          
end entity;

architecture rtl of timer is

  signal cnt_timer_2_5ms:   std_logic_vector(17 downto 0);

  signal cnt_timer_1s: std_logic_vector(4 downto 0);
  constant fdc_timer_1s: natural := 8;

  signal cnt_timer_125ms : std_logic_vector(5 downto 0);
  constant fdc_timer_125ms: natural := 50;

  signal cnt_timer_200ms: std_logic_vector(6 downto 0);--a�adido
  constant fdc_timer_200ms: natural := 80;--a�adido

  signal  cnt_timer_2_5_a_12_5: std_logic_vector(6 downto 0);
  signal  fdc_timer_2_5_a_12_5_var:  std_logic_vector(6 downto 0);

  signal cnt_timer_5_a_25: std_logic_vector(1 downto 0);
  --signal fdc_timer_5_a_25_var: std_logic_vector(7 downto 0); 
  signal reset_cnt_timer_5_a_25: std_logic;

begin

--  --Timer 2.5 ms (clk = 100 MHz)
  process(clk, nRst)
  begin
    if nRst = '0' then
      cnt_timer_2_5ms <= (0 => '1', others => '0');

    elsif clk'event and clk = '1' then
      if tic_2_5ms = '1' then
        cnt_timer_2_5ms <= (0 => '1', others => '0');
		  
      else
        cnt_timer_2_5ms <= cnt_timer_2_5ms + 1;

      end if;
    end if;
  end process;

  tic_2_5ms <= '1' when cnt_timer_2_5ms = fdc_timer_2_5ms else  
               '0';


--Timer 125 ms (clk = 100 MHz)
process(clk, nRst)
begin 
 if nRst = '0' then
     cnt_timer_125ms <= (0 => '1', others => '0');
 elsif clk'event and clk = '1' then 

   if tic_125ms = '1' then
        cnt_timer_125ms <= (0 => '1', others => '0');
		  
      elsif tic_2_5ms = '1' then
        cnt_timer_125ms <= cnt_timer_125ms + 1;

      end if;
 end if;

end process;

 tic_125ms <= '1' when cnt_timer_125ms = fdc_timer_125ms and tic_2_5ms = '1' else
               '0';


--timer 0.2 segundos 
process(clk, nRst)
 begin 
if nRst = '0' then
 cnt_timer_200ms <= (0 => '1', others => '0');
elsif clk'event and clk = '1' then
   if tic_200ms = '1' then 
     cnt_timer_200ms <= (0 => '1', others => '0');
   elsif tic_2_5ms = '1' then
     cnt_timer_200ms <= cnt_timer_200ms + 1;
   end if;
   
end if;
end process;

tic_200ms <= '1' when cnt_timer_200ms = fdc_timer_200ms and tic_2_5ms = '1' else
             '0';

  --Timer 1 s  
  process(clk, nRst)
  begin
    if nRst = '0' then
      cnt_timer_1s <= (0 => '1', others => '0');

    elsif clk'event and clk = '1' then
      if tic_1s = '1' then
        cnt_timer_1s <= (0 => '1', others => '0');
		  
      elsif tic_125ms = '1' then
        cnt_timer_1s <= cnt_timer_1s + 1;

      end if;
    end if;
  end process;

  tic_1s <= '1' when cnt_timer_1s = fdc_timer_1s and tic_125ms = '1' else
            '0';
------------------vamos a crear un timer  variable con la entrada cnt_mod_25--------------------

  --Timer x s--------------------------------------------------------------------------  
  process(clk, nRst)
  begin
    if nRst = '0' then
      cnt_timer_2_5_a_12_5 <= (0 => '1', others => '0');

    elsif clk'event and clk = '1' then
      if tic_2_5_a_12_5s = '1' or inc_periodo = '1' then
        cnt_timer_2_5_a_12_5 <= (0 => '1', others => '0');
		  
      elsif tic_125ms = '1' then
        cnt_timer_2_5_a_12_5 <= cnt_timer_2_5_a_12_5 + 1;

      end if;
    end if;
  end process;

  tic_2_5_a_12_5s <= '1' when cnt_timer_2_5_a_12_5 >= fdc_timer_2_5_a_12_5_var and tic_125ms = '1' else
                     '0';

fdc_timer_2_5_a_12_5_var <= "0010100" when cnt_mod_25 = "00101" else---5--20
                            "0011000" when cnt_mod_25 = "00110" else---6--24
                            "0011100" when cnt_mod_25 = "00111" else---7--28
                            "0100000" when cnt_mod_25 = "01000" else---8--32
                            "0100100" when cnt_mod_25 = "01001" else---9--36
                            "0101000" when cnt_mod_25 = "01010" else---10--40
                            "0101100" when cnt_mod_25 = "01011" else---11--44
                            "0110000" when cnt_mod_25 = "01100" else---12--48
                            "0110100" when cnt_mod_25 = "01101" else---13--52
                            "0111000" when cnt_mod_25 = "01110" else---14--56
                            "0111100" when cnt_mod_25 = "01111" else---15--60
                            "1000000" when cnt_mod_25 = "10000" else---16--64
                            "1000100" when cnt_mod_25 = "10001" else---17--68
                            "1001000" when cnt_mod_25 = "10010" else---18--72
                            "1001100" when cnt_mod_25 = "10011" else---19--76
                            "1010000" when cnt_mod_25 = "10100" else---20--80
                            "1010100" when cnt_mod_25 = "10101" else---21--84
                            "1011000" when cnt_mod_25 = "10110" else---22--88
                            "1011100" when cnt_mod_25 = "10111" else---23--92
                            "1100000" when cnt_mod_25 = "11000" else---24--96
                            "1100100" when cnt_mod_25 = "11001" else---25--100
                            "XXXXXXX";
------------------------------------------------------------------------------------------------
-- --Timer variable de 5 a 25s--------------------------------------------------------------------------  
--  process(clk, nRst)
--  begin
--    if nRst = '0' then
--      cnt_timer_5_a_25 <= (0 => '1', others => '0');
--
--    elsif clk'event and clk = '1' then
--      if tic_5_a_25s = '1' or inc_periodo = '1' then
--        cnt_timer_5_a_25 <= (0 => '1', others => '0');
--		  
--      elsif tic_125ms = '1' then
--        cnt_timer_5_a_25 <= cnt_timer_5_a_25 + 1;
--
--      end if;
--    end if;
--  end process;
--
--  tic_5_a_25s <= '1' when cnt_timer_5_a_25 >= fdc_timer_5_a_25_var and tic_125ms = '1' else
--                 '0';
--
--fdc_timer_5_a_25_var <= "00101000" when cnt_mod_25 = "00101" else---5--40
--                        "00110000" when cnt_mod_25 = "00110" else---6--48
--                        "00111000" when cnt_mod_25 = "00111" else---7--56
--                        "01000000" when cnt_mod_25 = "01000" else---8--64
--                        "01001000" when cnt_mod_25 = "01001" else---9--72
--                        "01010000" when cnt_mod_25 = "01010" else---10--80
--                        "01011000" when cnt_mod_25 = "01011" else---11--88
--                        "01100000" when cnt_mod_25 = "01100" else---12--96
--                        "01101000" when cnt_mod_25 = "01101" else---13--104
--                        "01110000" when cnt_mod_25 = "01110" else---14--112
--                        "01111000" when cnt_mod_25 = "01111" else---15--120
--                        "10000000" when cnt_mod_25 = "10000" else---16--128
--                        "10001000" when cnt_mod_25 = "10001" else---17--136
--                        "10010000" when cnt_mod_25 = "10010" else---18--144
--                        "10011000" when cnt_mod_25 = "10011" else---19--152
--                        "10100000" when cnt_mod_25 = "10100" else---20--160
--                        "10101000" when cnt_mod_25 = "10101" else---21--168
--                        "10110000" when cnt_mod_25 = "10110" else---22--176
--                        "10111000" when cnt_mod_25 = "10111" else---23--184
--                        "11000000" when cnt_mod_25 = "11000" else---24--192
--                        "11001000" when cnt_mod_25 = "11001" else---25--200
--                        "XXXXXXXX";
--
process (clk, nRst) 
begin 
if nRst <= '0' then 
    cnt_timer_5_a_25 <= "01";
elsif clk'event and clk = '1' then 
   if reset_cnt_timer_5_a_25 = '1'  then
        cnt_timer_5_a_25 <= "01";
   elsif tic_2_5_a_12_5s = '1' then
        cnt_timer_5_a_25 <= cnt_timer_5_a_25 + 1;
   end if;
end if;
end process;

reset_cnt_timer_5_a_25 <= '1' when cnt_timer_5_a_25 >= "10" and tic_2_5_a_12_5s = '1' else
                          '0';
tic_5_a_25s <= '1' when cnt_timer_5_a_25 = "01" and tic_2_5_a_12_5s = '1' else
               '0';

end rtl;