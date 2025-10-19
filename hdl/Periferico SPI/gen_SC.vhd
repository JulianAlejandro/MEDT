--    Designer: DTE
--    Versión: 1.0
--    Fecha: 21-11-2016


library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity gen_SC is
port(clk:           in     std_logic;
     nRst:          in     std_logic;
     ena_SC:        in     std_logic;  -- Habilitacion de la generacion de reloj
     ena_out_SIO:   buffer std_logic;  -- Habilitacion de desplazamiento del registro de salida SIO
     ena_in_SIO:    buffer std_logic;  -- Habilitacion de desplazamiento del registro de entrada SIO
    -- nCS:           buffer std_logic;  -- Segnal de chip select
     SC_up:	    buffer std_logic;  -- Segnal que se activa en los flancos de subida de SC. Util para llevar la cuenta de los pulsos de SC
     SC:            inout  std_logic   -- Reloj SPI generado
    );
end entity;

architecture rtl of gen_SC is
  -- Constantes correspondientes a las especificaciones de tiempo I2C en modo FAST
  -- Reloj de 100 MHz
  constant SPI_T_SC:        natural := 100;       -- Valor implementado = 1 us (fSCmax = 1 MHz) 
  constant SPI_T_SC_L:      natural := 50;        -- Valor implementado = 500ns 
  constant SPI_T_SC_H:      natural := 50;        -- Valor implementado = 500ns 

  constant SPI_t_CS_SC:       natural := 30;        -- Valor implementado = 3000 ns. Tiempo que tiene que pasar desde la activacion de nCS hasta la generacion de reloj.

  constant SPI_t_sample:     natural := SPI_T_SC_H/2; -- Se muestrea SIO en el centro del pulso


  -- Cuenta para generacion de SC y salidas
  signal cnt_SC:           std_logic_vector(6 downto 0);
  signal cnt_start_SC:     std_logic_vector(4 downto 0);

  -- Segnales internas para el control del buffer three-state
  signal n_ctrl_SC:     std_logic;
  signal n_ctrl_SC_reg: std_logic;

  signal start: std_logic;    -- Segnal para que SC_up no se ponga a 1 en el momento de iniciar la transferencia
  signal ena_gen_SC: std_logic;  -- Segnal que habilita la generacion de reloj habiendo dejado pasaar un tiempo desde que se activo el nCS

begin

  --nCs <= not ena_SC;  -- Activo a nivel bajo
  
  -- Generacion de SC
  process(clk, nRst)
  begin
    if nRst = '0' then
      cnt_SC <= (0 => '1', others => '0');

    elsif clk'event and clk = '1' then
      if ena_gen_SC = '1' then                             -- Si ena_SC, cuenta hasta SPI_T_SC 
        if cnt_SC < SPI_T_SC then
          cnt_SC <= cnt_SC + 1;
          start <= '0';
     
        else
          cnt_SC <= (0 => '1', others => '0'); 
	  start <= '1';
        end if;
     end if;
    end if;
  end process;

  -- Proceso para registrar la segnal n_ctrl_SC, y por lo tanto retrasarla 1 ciclo de reloj para que dicha segnal no tenga glitches. Por lo tanto es necesario, retrasar la segnal
 
  process(clk, nRst)
  begin
    if nRst = '0' then
      n_ctrl_SC_reg <= '1';		-- Reposo a '1'

    elsif clk'event and clk = '1' then
	n_ctrl_SC_reg <= n_ctrl_SC;
    end if;
  end process;

  -- Contador para que pasen como minimo medio periodo hasta el comienzo de la generacion de reloj.
  process(clk, nRst)
  begin
    if nRst = '0' then
      cnt_start_SC <= (0 => '1', others => '0');		-- Reposo a '1'

    elsif clk'event and clk = '1' then
      if ena_SC = '1' then
        if ena_gen_SC = '0' then
	   cnt_start_SC <= cnt_start_SC + 1;
	end if;
      else 
	 cnt_start_SC <= (0 => '1', others => '0');
      end if;
    end if;
  end process;

  ena_gen_SC <= '1' when cnt_start_SC = SPI_t_CS_SC else 
                '0';

  ena_in_SIO <= ena_gen_SC when cnt_SC = (SPI_T_SC_H + SPI_t_sample) else       -- captura bit de SDA. Vale para habilitar el muestreo de un dato en el tiempo de muesteo especificdo.
                '0'; 
	
  ena_out_SIO <= ena_SC when cnt_SC =  SPI_t_sample else     -- desplaza bit hacia SDA. Vale para habilitar la escritura de los datos en SDA (temporizacion)
                 '0';	

  
   SC_up <=  ena_SC and start when cnt_SC = 1 else                                                    -- flanco de subida de SC
             '0';

   n_ctrl_SC <= '0' when cnt_SC < SPI_T_SC_H else                                
                '0' when cnt_SC = SPI_T_SC   else                               
		  ena_SC;  

   SC <= n_ctrl_SC_reg when n_ctrl_SC_reg = '0' else                     
        '1';


end rtl;
