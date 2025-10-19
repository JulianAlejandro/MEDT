--    Designer: DTE
--    Versión: 1.0
--    Fecha: 25-11-2016 

library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity reg_in_SIO is
port(clk:              in     std_logic;
     nRst:             in     std_logic;
     SIO_in      :     in     std_logic;                     -- SDA SPI filtrado
     leer_bit_SIO:     in     std_logic;                     -- Habilitacion de lectura de bit
     reset_reg_in_SIO: in     std_logic;                     -- Reset del registro de lectura
     dato_out:         buffer std_logic_vector(15 downto 0)   -- byte leido. Debe de ser de 16 bits
    );
end entity;

architecture rtl of reg_in_SIO is
begin
  -- Registro de datos leidos     
  process(clk, nRst)
  begin
    if nRst = '0' then
       dato_out <= (others => '0');

    elsif clk'event and clk = '1' then                     
      if reset_reg_in_SIO = '1' then  -- Reset sincrono del registro
        dato_out <= (others => '0');

      elsif  leer_bit_SIO = '1' then  -- Captura el bit de entrada SIO y desplaza el resto de bits del registro
          dato_out <= dato_out(14 downto 0) & SIO_in;

      end if;
    end if;
  end process;
end rtl;
