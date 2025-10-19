--Displays --version de hito2 
--debe tener una entrada de inidicador de 
--version 16/6/2019
--final
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;


entity displays is port(
    clk               : in std_logic;--BIEN
    nRst              : in std_logic;--BINE
    tic_2_5ms         : in std_logic;--BIEN
    temp_BCD          : in std_logic_vector(15 downto 0);--BIEN
    sig_temp          : in std_logic;--BIEN
    C_K               : in std_logic;--a 0 grados y a 1 kelvin--BIEN
    on_off            : in std_logic;--BIEN
	
    tic_5_a_25s       : in std_logic;--NO SE SABE
    cnt_mod_25        : in std_logic_vector(4 downto 0);--BIEN
    tic_200ms         : in std_logic;--para gestionar el parpadeo

    mux_disp          : buffer std_logic_vector(7 downto 0);
    seg               : buffer std_logic_vector(7 downto 0)
    );  
end entity;

architecture rtl of displays is
 

--señal de control de multiplexacio
  signal ctrl_mux:  std_logic_vector(7 downto 0);

--señal en la que se carga el valor codificado de cada simbolo
 signal BCD: std_logic_vector(4 downto 0);
 
 signal cero_cen_dec: std_logic_vector(1 downto 0);

 signal cnt_monoestable_1s : std_logic_vector(8 downto 0);

 signal dec_cnt_mod_25_BCD:   std_logic_vector(3 downto 0);
 signal uni_cnt_mod_25_BCD : std_logic_vector(3 downto 0);

 signal pulso_monoestable_1s: std_logic;

 signal unidades_BCD_5Bit: std_logic_vector(4 downto 0);

signal muestra_valor: std_logic;
signal permuta_valor: std_logic;

--DECLARACION DE CONSTANTE DECODIFICACION
  constant symb_grados:     std_logic_vector(3 downto 0) := "1010";
  constant symb_menos:    std_logic_vector(3 downto 0):= "1011" ;
  constant symb_kelvin:    std_logic_vector(3 downto 0):= "1100";
  constant symb_apagado:    std_logic_vector(3 downto 0):= "1101"; 


begin

cero_cen_dec <= "01" when  temp_bcd(15 downto 12) = 0 and temp_bcd(11 downto 8) = 0  else --si el numero tiene cero en decenas y centenas
                "10" when  temp_bcd(15 downto 12) = 0 and temp_bcd(11 downto 8) /= 0 else--si el numero tiene un cero en las centenas pero no en decenas  
                "11" when temp_bcd(15 downto 12) /= 0  --si no tiene un cero en centenas 

                else "XX"; 

--control de multiplexacion de displays----------------------
catodos: process(clk, nRst)
  begin
    if nRst = '0' then
      ctrl_mux <= "00000001";
    elsif clk'event and clk = '1' then
      if tic_2_5ms = '1' then
        ctrl_mux <= ctrl_mux(6 downto 0) & ctrl_mux(7);
      end if;
    end if;
  end process catodos;

--segnal de multiplexacion
mux_disp <= not ctrl_mux;--activa a nivel bajo
--------------------------------------------------------------------------
--------        1<------- primer display
--------        2<------- segundo display
--------        4<------- tercero display
--------        8<------- cuarto display
--------        16<-------quinto display


 -- Mux decodificador BCD-7seg
  BCD <= '0'&symb_grados           when on_off = '0' and C_K = '0' and ctrl_mux = 1  else--dysplay 0
         '0'&symb_kelvin           when on_off = '0' and C_K = '1' and ctrl_mux = 1  else

--en cualquiera de los casos si hay decimales, es 5 o 0 --añadido         
         '0'&temp_BCD(3 downto 0)  when on_off = '0' and  ctrl_mux = 2 and muestra_valor = '0' else--dysplay 1
         
--en caso de estar la medida en kelvin se representa directamente la entrada
         '1'&temp_BCD(7 downto 4)  when on_off = '0' and C_K= '1'  and ctrl_mux = 4  and muestra_valor = '0' else-- display2
         '0'&temp_BCD(11 downto 8) when on_off = '0' and C_K = '1' and ctrl_mux = 8  and muestra_valor = '0' else--display3
         '0'&temp_BCD(15 downto 12)when on_off = '0' and C_K = '1' and ctrl_mux = 16 and muestra_valor = '0' else--display4

--en caso de estar activado el modo de medida en grados centigrados
--en caso de no haber un cero en las centenas se muestra en el display normal
         '1'&temp_BCD(7 downto 4)  when on_off = '0' and C_K = '0' and cero_cen_dec = "11" and ctrl_mux = 4 and muestra_valor = '0' else
         '0'&temp_BCD(11 downto 8) when on_off = '0' and C_K = '0' and cero_cen_dec = "11" and ctrl_mux = 8 and muestra_valor = '0' else
         '0'&temp_BCD(15 downto 12)when on_off = '0' and C_K = '0' and cero_cen_dec = "11" and ctrl_mux = 16 and muestra_valor = '0' else
--en caseo de haber un cero en centenas pero no en decenas
         '1'&temp_BCD(7 downto 4)  when on_off = '0' and C_K = '0' and cero_cen_dec = "10" and ctrl_mux = 4 and muestra_valor = '0' else
         '0'&temp_BCD(11 downto 8) when on_off = '0' and C_K = '0' and cero_cen_dec = "10" and ctrl_mux = 8 and muestra_valor = '0' else
         '0'&symb_apagado          when on_off = '0' and C_K = '0' and cero_cen_dec = "10" and sig_temp = '0' and ctrl_mux = 16 and muestra_valor = '0' else
         '0'&symb_menos            when on_off = '0' and C_K = '0' and cero_cen_dec = "10" and sig_temp = '1' and ctrl_mux = 16 and muestra_valor = '0' else
--en caso de haber un cero en centenas y en decenas
         '1'&temp_BCD(7 downto 4)  when on_off = '0' and C_K = '0' and cero_cen_dec = "01" and ctrl_mux = 4 and muestra_valor = '0' else
         '0'&symb_apagado          when on_off = '0' and C_K = '0' and cero_cen_dec = "01" and sig_temp = '0' and ctrl_mux = 8 and muestra_valor = '0' else
         '0'&symb_menos            when on_off = '0' and C_K = '0' and cero_cen_dec = "01" and sig_temp = '1' and ctrl_mux = 8 and muestra_valor = '0' else
         '0'&symb_apagado          when on_off = '0' and C_K = '0' and cero_cen_dec = "01" and ctrl_mux = 16 and muestra_valor = '0' else

--en el dysplay 5 debe estar apagado
         '0'&symb_apagado          when on_off = '0' and ctrl_mux = 32 else
--en el display6 unidades del periodo de actualizacion.
         '0'&uni_cnt_mod_25_BCD    when on_off = '0' and ctrl_mux = 64 else
--en el display7 decenas del periodo de actualizacion.
         '0'&dec_cnt_mod_25_BCD    when on_off = '0' and ctrl_mux = 128 else
         '0'&symb_apagado;         
   

-----------------------------------------------------------
-- Decodificador BCD (ampliado) a 7 segmentos: salidas activas a nivel alto
  process(BCD)
  begin
    case BCD is            --abcdefg
       when "00000" => seg <= '0'&"1111110"; -- 0 
      when "00001" => seg <= '0'&"0110000"; -- 1
      when "00010" => seg <= '0'&"1101101"; -- 2 
      when "00011" => seg <= '0'&"1111001"; -- 3
      when "00100" => seg <= '0'&"0110011"; -- 4
      when "00101" => seg <= '0'&"1011011"; -- 5
      when "00110" => seg <= '0'&"1011111"; -- 6
      when "00111" => seg <= '0'&"1110000"; -- 7
      when "01000" => seg <= '0'&"1111111"; -- 8
      when "01001" => seg <= '0'&"1110011"; -- 9
      when "01010" => seg <= '0'&"0001101"; -- Grados (c)
      when "01011" => seg <= '0'&"0000001"; -- sgn - 
      when "01100" => seg <= '0'&"1100011";-- kelvin
      when "01101" => seg <= '0'&"0000000";  --apagado
      when "10000" => seg <= '1'&"1111110";--0 dp
      when "10001" => seg <= '1'&"0110000";--1 dp
      when "10010" => seg <= '1'&"1101101";--2 dp
      when "10011" => seg <= '1'&"1111001";--3 dp
      when "10100" => seg <= '1'&"0110011";--4 dp
      when "10101" => seg <= '1'&"1011011";--5 dp
      when "10110" => seg <= '1'&"1011111";--6 dp
      when "10111" => seg <= '1'&"1110000";--7 dp
      when "11000" => seg <= '1'&"1111111";--8 dp
      when "11001" => seg <= '1'&"1110011";--9 dp
      when others  => seg <= "XXXXXXXX";
  
    end case;
  end process;
-----------------------------------------------------------------
-------------------------cambio a bcd de cnt_mod_25-------------------------

dec_cnt_mod_25_BCD <= "0000" when cnt_mod_25 < "01010" else
                      "0001" when cnt_mod_25 >= "01010" and cnt_mod_25 < 20 else
                      "0010" when cnt_mod_25 >= "10100" else
                      "XXXX";
unidades_BCD_5Bit <=  cnt_mod_25 - 20 when dec_cnt_mod_25_BCD = "0010" else
                      cnt_mod_25 - 10 when dec_cnt_mod_25_BCD = "0001" else
                      cnt_mod_25 when dec_cnt_mod_25_BCD = "0000" else
                      "XXXXX";
uni_cnt_mod_25_BCD <= unidades_BCD_5BIT(3 downto 0);
-------------------------------------------------------------------------------------
---------------------------monoestable ------------------------------------
--este monoestable se activa cada vez que e ejecuta un incremento de periodo de presentacion en display
process(clk, nRst)
begin 
if nRst = '0' then 
    cnt_monoestable_1s <= (others => '0');
elsif clk'event and clk = '1' then 
   if tic_5_a_25s = '1' then--triguer = 1
      cnt_monoestable_1s <= "000000001";
   elsif pulso_monoestable_1s = '1' and tic_2_5ms = '1' then
       if cnt_monoestable_1s /= 400 then  
      cnt_monoestable_1s <= cnt_monoestable_1s + 1; 
       else
      cnt_monoestable_1s <= (others => '0');
       end if;
    end if;
end if;
end process;

pulso_monoestable_1s <= '1' when cnt_monoestable_1s /= 0 else '0';

-----------------------------------------------------------------------------
--circuito para gestionar los parapadeos cada vez que se efectua una actualizacion de medida
process(clk, nRst)
 begin 
if nRst = '0' then 
   permuta_valor <= '0';
elsif clk'event and clk = '1' then
   if tic_200ms = '1' then 
     permuta_valor <= not permuta_valor;
   end if; 
end if;

end process;

muestra_valor <= '1' when pulso_monoestable_1s = '1' and permuta_valor = '1' else
                 '0';

end rtl;