--VERSION 13/6/2019 hito3
--MODIFICADO EN PRUEBAS PRUEBAS 
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity ctrl_SPI is
port(clk:           in std_logic;
     nRst:          in std_logic;

     -- Entradas de control externo
     ini:           in std_logic;                    -- Orden de inicio de transaccion

     -- Entradas de temporizacion del bus SPI
     ena_in_SIO:    in std_logic;                    -- Habilita lectura de SIO
     ena_out_SIO:   in std_logic;                    -- Habilita escritura de SIO.
     SC_up:         in std_logic;                    -- Flancos de subida de SC
     tic_2_5ms:     in std_logic;

     -- Salidas para el control externo
     fin_tx:        buffer std_logic;                -- Fin de transaccion  

     -- Salida de control del generador de temporizaciones y SC
     ena_SC:        buffer std_logic;                -- Habilitación de generación de CL
     nCS:           buffer std_logic;		     -- Segnal de chip select
     -- Salidas de control del registro de escritura de SIO
     carga_reg_out_SIO:    buffer std_logic;         -- Orden de carga de dato
     dato_wr:              buffer std_logic_vector(15 downto 0);
     desplaza_reg_out_SIO: buffer std_logic;          -- Habilitacion de escritura de bit
     ena_reg_out_Z:        buffer std_logic;          -- Habilitacion del registro de salida en alta impedancia.

     -- Salidas de control del registro de lectura de SIO
     leer_bit_SIO:         buffer std_logic;         -- Habilitacion de lectura de bit
     reset_reg_in_SIO:     buffer std_logic);        -- Reset del registro de lectura

end entity;

architecture rtl of ctrl_spi is
-- Estado del gestor del bus y segnales de control derivadas
  type t_estado is (libre, recibir_datos, cargar_byte,espera_1Tclk, tx_datos, inhabilitar_SC, stop, espera_500ms);
  signal estado: t_estado;

-- Contador del numero de pulsos y bytes
  signal cnt_pulsos_SC:   std_logic_vector(4 downto 0);    -- Segnal para contar el numero de pulsos de SC
  
  --signal num_bytes_tx:    std_logic_vector(1 downto 0);    -- Segnal que lleva la cuenta del numero de bytes tx
    signal primera_escritura: std_logic;--AÑADIDO
    signal final_transmision: std_logic; 
    signal cnt_espera_500ms: std_logic_vector(7 downto 0); 

begin
  -- Maquina de estados para el control de transacciones
  process(clk, nRst)
  begin
    if nRst = '0' then
      estado <= libre;
      cnt_pulsos_SC <= "00000";                       -- Cuenta pulsos de SC
      dato_wr <= X"FFFF";
      --num_bytes_tx <= "00";
      fin_tx         <= '1';
      ena_reg_out_Z <= '1'; 
      primera_escritura <= '1'; --AÑADIDO
      final_transmision <= '0';                                 

    elsif clk'event and clk = '1' then
      case estado is
        when libre => 
          primera_escritura <= '1'; 
          final_transmision <= '0';
	  fin_tx <= '0';      
	  ena_reg_out_Z <= '1';                        -- Preparado para transmitir
          if ini = '1' then                           -- Orden de start
            estado <= recibir_datos;                   
            
          end if;

	when recibir_datos =>
	  if cnt_pulsos_SC = 16 then
	     estado <= cargar_byte;

          elsif SC_up = '1' then
	     cnt_pulsos_SC <= cnt_pulsos_SC + 1;
	  end if;

        when cargar_byte =>                           -- Carga byte (

	     ena_reg_out_Z <= '0';
           		      
             cnt_pulsos_SC <= "00000";  
          if primera_escritura = '1' then --AÑADIDO
                 dato_wr <= X"0000";
                  estado <= espera_1Tclk;	
                     --AÑADIDO
          else
                 dato_wr <= X"ffff";
                  estado <= espera_1Tclk;
                  final_transmision <= '1';	
                 --AÑADIDO
          end if;
                 -- Inicializa
       when espera_1Tclk =>--estado para que primera transaccion cambie de estado y poder usar esa señal
               estado <= tx_datos;

        when tx_datos =>                               -- Transmisiones de 1 byte
          ena_reg_out_Z <= '0';
          
	  if cnt_pulsos_SC = 16 then   
            if final_transmision = '1' then                 
                 estado <= inhabilitar_SC;
            else 
                 ena_reg_out_Z <= '1';
                 fin_tx <= '0';      
	         cnt_pulsos_SC <= "00000";
                 estado <= espera_500ms; 
                --estado <= recibir_datos;
                 cnt_espera_500ms <= "00000000";
                 primera_escritura <= not primera_escritura;
            end if;
          elsif ena_out_SIO = '1' then    
            cnt_pulsos_SC <= cnt_pulsos_SC + 1;
           
          end if;
        when espera_500ms =>
           if cnt_espera_500ms = "11001000" then--200*2_5ms  
              estado <= recibir_datos;
           elsif tic_2_5ms = '1' then  
              cnt_espera_500ms <= cnt_espera_500ms + 1;
           end if;
        when inhabilitar_SC => 
	   ena_reg_out_Z <= '0';                         
          if SC_up = '1' then                          
            estado <= stop;                            

          end if;
     
        when stop =>  
        if primera_escritura = '0' then
                fin_tx  <= '1'; 
        end if;                          
            estado  <= libre;                            
            --num_bytes_tx <= "00";                            
	    cnt_pulsos_SC <= "00000"; 
	    ena_reg_out_Z <= '1';
         
      end case;
    end if;
  end process;


  nCS <= '1' when ena_SC = '0' or estado = espera_500ms else
         '0';


  --ena_reg_out_Z <= '0' when estado = tx_byte  else	  
   --                '1';

  ena_SC <= '1' when estado /= libre and estado /= stop else  -- Se habilita tras ini
             '0';                                              
                                                              

  -- Control del registro de salida: 

  carga_reg_out_SIO <=  '1' when estado = espera_1Tclk else   -- Carga el byte a transmitir... 
                        '0';                                         -- ...preservando el valor de SIO (bit mas alto del registro)
                                                
              
  desplaza_reg_out_SIO <= ena_out_SIO when estado = tx_datos  else 
                          '0';                                    


  -- Control del registro de entrada:

  leer_bit_SIO <= ena_in_SIO when estado = recibir_datos and primera_escritura = '0' else --AÑADIDO           
                  '0';        

  reset_reg_in_SIO <= ini when estado = libre else                -- Se resete al principio de cualquier tx
                      '0'; 

end rtl;