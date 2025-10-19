
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity periferico_SPI is
port(clk:           in     std_logic;
     nRst:          in     std_logic;
     ini:           in     std_logic;
     tic_2_5ms:      in     std_logic;                     -- Orden de inicio de transaccion    
     SDAT:          inout  std_logic;                     -- Linea de datos bidireccional                      
     fin_tx_temp:   buffer std_logic;                     -- Lectura o escritura de byte completa    
     dato_out:      buffer std_logic_vector(15 downto 0); -- dato leido de la linea
     SC:            inout  std_logic;                      -- Reloj SPI generado
     nCS:           buffer std_logic
    );
end entity;

architecture estructural of periferico_SPI is
  signal SC_UP:                std_logic; 
  signal carga_reg_out_SIO:    std_logic;                      -- Habilitación de desplazamiento del registro de entrada SDA
  signal desplaza_reg_out_SIO: std_logic;                      -- Habilitación de la condición de stop
  signal leer_bit_SIO:         std_logic;                      -- Indicación de disponibilidad para nuevas transferencias
  signal reset_reg_in_SIO:     std_logic;                      -- Salida que se aciva en los flancos de subida de SCL
  signal ena_SC:               std_logic;                      -- Habilitacion de la generacion de reloj SC
  signal SIO_filtrado:         std_logic;                      -- Dato SIO filtrado
  signal ena_out_SIO:          std_logic;                      -- Habilitacion de desplazamiento del registro de salida SIO
  signal ena_in_SIO:           std_logic;                      -- Habilitacion de desplazamiento del registro de entrada SIO
  signal ena_reg_out_Z:        std_logic;		       -- Habilitacion del registro de salida en alta impedancia  
  signal SIO_in:               std_logic;    		       -- 
  signal dato_wr:              std_logic_vector(15 downto 0);   -- Dato de 2 bytes a escribir por el interfaz SPI
 

begin

  U0: entity work.ctrl_SPI(rtl)                
      port map(clk                  => clk, 
               nRst                 => nRst, 
               ini                  => ini, 
               ena_out_SIO          => ena_out_SIO, 
               ena_in_SIO           => ena_in_SIO,
               fin_tx               => fin_tx_temp, 
               ena_SC               => ena_SC, 
               SC_up                => SC_up,
	       nCS		    => nCS,
               carga_reg_out_SIO    => carga_reg_out_SIO, 
               dato_wr              => dato_wr, 
               desplaza_reg_out_SIO => desplaza_reg_out_SIO,
               reset_reg_in_SIO     => reset_reg_in_SIO, 
	       ena_reg_out_Z	    => ena_reg_out_Z,
               leer_bit_SIO         => leer_bit_SIO,
               tic_2_5ms            => tic_2_5ms ); 

  U1: entity work.gen_SC(rtl)                
      port map(clk                  => clk, 
               nRst                 => nRst, 
               ena_SC               => ena_SC,
               ena_out_SIO          => ena_out_SIO,
               ena_in_SIO           => ena_in_SIO,
               SC_up                => SC_up,
               SC                   => SC);

  U2: entity work.reg_in_sio(rtl)                
      port map(clk                  => clk, 
               nRst                 => nRst,  
               SIO_in               => SDAT, 
               leer_bit_SIO         => leer_bit_SIO,
	       dato_out             => dato_out, 
               reset_reg_in_SIO     => reset_reg_in_SIO);

  U3: entity work.reg_out_sio(rtl)                
      port map(clk                  => clk, 
               nRst                 => nRst,  
               dato_in              => dato_wr,
               carga_reg_out_SIO    => carga_reg_out_SIO,
               desplaza_reg_out_SIO => desplaza_reg_out_SIO,
	       ena_reg_out_Z	    => ena_reg_out_Z,
               SIO_out              => SDAT);

end estructural;