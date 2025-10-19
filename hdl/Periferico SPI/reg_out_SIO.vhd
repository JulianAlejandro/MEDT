--    Designer: DTE
--    Versión: 1.0
--    Fecha: 25-11-2016 
 
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity reg_out_SIO is
port(clk:                  in     std_logic;
     nRst:                 in     std_logic;
     dato_in:              in     std_logic_vector(15 downto 0);  -- Dato a transmitir
     carga_reg_out_SIO:    in     std_logic;                      -- Orden de carga de dato 
     ena_reg_out_Z:        in     std_logic;			  -- Habilitacion del registro de salida en alta impedancia.
     desplaza_reg_out_SIO: in     std_logic;                      -- Habilitacion dedesplazamiento de bit a SIO (desplazamiento a izquierdas)
     SIO_out:              buffer  std_logic                      -- Dato SPI en linea
    );
end entity;

architecture rtl of reg_out_SIO is
  -- Registro de dato en linea
  signal reg_SIO: std_logic_vector(15 downto 0);

begin
 
  process(clk, nRst)
  begin
    if nRst = '0' then
      reg_SIO <= (others => '0');

    elsif clk'event and clk = '1' then

      if carga_reg_out_SIO = '1' then         -- Se carga el byte. 8 bits menos significativos correspondientes a dato_in
         reg_SIO <= dato_in;

      elsif desplaza_reg_out_SIO = '1' then   -- Se desplaza un bit a SIO y se introduce un '1' por la derecha
	 reg_SIO <= reg_SIO(14 downto 0) & '1';
	   
      end if;
    end if;
  end process;

  -- Salida. 

  SIO_out <= 'Z' when ena_reg_out_Z = '1' else 
	     reg_SIO(15) when desplaza_reg_out_SIO = '1' and ena_reg_out_Z = '0' else    -- Cuando no se escriba un dato en la linea, la salida debe de quedarse en 
	     reg_SIO(15);					   		         -- alta impedancia para no cargar la linea y poder recibir datos.

end rtl;
