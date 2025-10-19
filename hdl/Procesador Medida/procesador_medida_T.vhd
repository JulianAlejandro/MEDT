
--    Designer: DTE
--    Version: 1.0
--    Fecha: 25-11-2016 
 
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity procesador_medida_T is
generic(fdc_cnt_4s: natural := 32
         ); 
port(clk:         in     std_logic;
     nRst:        in     std_logic;

     -- Temporizacion
     tic_125ms:   in     std_logic; 

     -- Interfaz periferico SPI
     dato_temp:   in     std_logic_vector(15 downto 0);
     fin_tx_temp: in 	 std_logic;

     -- Interfaz periferico I2C
     we:          buffer std_logic;
     rd:          buffer std_logic;
     add:         buffer std_logic_vector(1 downto 0);
     dato_w:      buffer std_logic_vector(7 downto 0);
     dato_r:      in     std_logic_vector(7 downto 0);

     -- Interfaz presentacion
     temp_BCD:    buffer std_logic_vector(15 downto 0);
     C_K:         buffer std_logic;
     on_off:      buffer std_logic;
     sgn_T:       buffer std_logic;

     cnt_mod_25:  buffer std_logic_vector(4 downto 0);
     inc_periodo: buffer std_logic;
     

     salida_led:   buffer std_logic);          

end entity;

architecture rtl of procesador_medida_T is
  signal dato_leido: std_logic_vector(15 downto 0);

  type   t_estado is (espera_tic, wr_reg_dir, wr_reg_rd, wr_ini, espera_fin_tx, rd_FIFO_numb_bytes, rd_FIFO); 
                          
  signal estado: t_estado;

  type   t_estado_pulso is (inactivos, p0_on, p1_on ,espera);--a�adido

  signal estado_pulso: t_estado_pulso;--a�adido

  signal nWR:         std_logic;
  signal numb_bytes:  std_logic_vector(2 downto 0);

  signal temperatura: std_logic_vector(15 downto 0);
  signal sens_cap:    std_logic_vector(1 downto 0);

  -- Para convertir el dato leido a T  en BN
  signal datoT:    std_logic_vector(8 downto 0);

  signal temp_bin: std_logic_vector(8 downto 0);
  signal temp_bin_reg: std_logic_vector(8 downto 0);
  
  -- Para convertir el valor seleccionado a BCD
  signal t_DU:        std_logic_vector(8 downto 0);
  signal t_sum_bin_1: std_logic_vector(4 downto 0);
  signal t_carry_BCD: std_logic_vector(1 downto 0);

  signal t_centenas_BCD: std_logic_vector(2 downto 0);
  signal t_decenas_BCD:  std_logic_vector(3 downto 0);
  signal t_unidades_BCD: std_logic_vector(3 downto 0);

  -- Control de los sensores capacitivos.
  signal cnt_4s:              std_logic_vector(5 downto 0);
  signal tic_4seg: 	      std_logic;
  signal sens_izq_conf:	      std_logic;
  signal sens_cap_izq_reg:    std_logic;
  signal sens_cap_filtrado:   std_logic_vector(1 downto 0);

  signal t_decimas_bcd: std_logic_vector(2 downto 0);--a�adido
  signal pulso_largo_derecho: std_logic;
  signal reset_pulso_largo: std_logic;
 
  type t_estado_boton is (espera_activo, espera_desactivo);
  signal estado_boton: t_estado_boton;
  
  signal tic_mod_25: std_logic;
 
  
begin
  -- SLAVE ADDR: 0x37
  -- Reg BOTT_STAT: 0xAA

  -- Automata de Mealy con salidas registradas que realiza medidas periodicas
  -- acerca del estado de los botones capacitivos
  process(clk, nRst)
  begin
    if nRst = '0' then
      estado <= espera_tic;
      we <= '0';
      rd <= '0';
      add <= "11";   
      dato_w <= X"37"; -- 0011 0111
      dato_leido <= X"0000";
      nWR <= '0';
      sens_cap <= "00";
      numb_bytes <= "000";

    elsif clk'event and clk = '1' then
      case estado is
        when espera_tic =>                                -- Espera tic para escribir (nWR = 0) y si esta disponible el interfaz I2C
          if (tic_125ms = '1' and dato_r(0) = '1')   or (not(sens_cap = "00") and dato_r(0) = '1') then 
            salida_led <= not salida_led;
            we <= '1';                                    -- Prepara escritura en fifo wr del
            add <= "00";                                  -- byte de direccion I2C (sea W o R)
            dato_w <= "0110111" & nWR;                   
                                      
            sens_cap <= dato_leido(9 downto 8);                                                                                                                                   -- Se carga el dato leido de la anterior transaccion 
            estado <= wr_reg_dir;                       -- Se va al estado de preparar escritura de
            numb_bytes <= "010";                        -- xAA; que indica el registro que queremos leer
                                                        -- transferencia es 2 
          else
            we <=  '0';  

          end if;

        when wr_reg_dir =>                                -- En escritura, tras escribir la direccion del registro  
          dato_w <= X"AA";                                -- que queremos leer, se ordena la ejecucion de la operacion
          estado <= wr_ini;   

        when wr_reg_rd =>                                 -- En lectura, tras escribir  el numero de bytes a
          estado <= wr_ini;                               -- leer (2), se ordena la ejecucion de la lectura
          dato_w <= X"02";    
          add <= "01";      

        when wr_ini =>                                    -- Prepara la escritura del comando de inicio de 
          add <= "11";                                    -- transferencia (con lectura de todos los bytes)
          dato_w <= X"01";                                -- y se va al estado de espera de fin de transferencia
          estado <= espera_fin_tx;

        when espera_fin_tx =>                             -- Lee el registro de estado para detectar el
          we <= '0';                                      -- fin de transaccion
          if dato_r(1 downto 0) = "11" and we ='0' then   -- Si finalizo correctamente, se prepara la
            estado <= rd_FIFO_numb_bytes;                 -- lectura del numero de bytes leidos, para comprobar
            add <= "01";                                  -- que coincide con el esperado

          elsif dato_r(1 downto 0) = "01" then            -- Si no finalizo correctamente es que el sensor no ha salido de su estado de reposo
            we <= '1';              		          -- y nos envia NACKs hasta que este disponible.
            add<= "00";                   		  
	    if nWR = '0' then				  -- Si estamos en escritura y se ha recibido una NACK por parte del sensor,
	    dato_w <= "0110111" & '0'; 			  -- volvemos a realizar una operacion de escritura hasta que el sensor este disponible	
	    estado <= wr_reg_dir;		          -- y nos devuelva un ACK
	    numb_bytes <= "010";
	    else			
	       dato_w <= "0110111" & '1'; 		  -- Si por el contrario nos encontramos en una operacion de lectura nWR = 1
	       estado <= wr_reg_rd;			  -- volvemos a realizar una operacion de lectura hasta que el sensor este disponible.
	       numb_bytes <= "011";
	 end if;
          end if;   

        when rd_FIFO_numb_bytes =>                        -- Si el numero de datos leidos es correcto, 
          if dato_r = numb_bytes then                     -- se va al estado de lectura de la fifo RD, con
            estado <= rd_FIFO;                            -- la lectura preparada
            numb_bytes <= numb_bytes - 1;
            rd <= '1';
            add <= "00";
 	  else
            we <= '1';              		          -- Si el numero de bytes de la transferencia no coinciden, volvemos a realizar una 
            add<= "00";                   		  -- operacion de escritura o lectura en funcion de la operacion que se estuviera llevando 
	    if nWR = '1' then				  -- a cabo nWR = 0 (escritura) o nWR = 1 (lectura)
	      dato_w <= "0110111" & '0'; 
	      estado <= wr_reg_dir;
	      numb_bytes <= "010";
	    else
	       dato_w <= "0110111" & '1'; 
	       estado <= wr_reg_rd;
	       numb_bytes <= "011";
	 end if;

          end if;   

        when rd_FIFO =>                                   -- Los datos leidos de la fifo se registran en un dato
          dato_leido <= dato_leido(7 downto 0) & dato_r;  -- de 2 bytes
          if numb_bytes = 0 then   			  -- Si se ha finalizado de leer los bytes de la FIFO, dependiendo de la ultima operacion que se haya hecho:
	    if nWR = '1' then                             -- Si la ultima operacion ha sido una lectura, se vuelve al estado de esperar un nuevo tic para comenzar una
            estado <= espera_tic;                         -- nueva transaccion de escritura
            rd <= '0';                                    -- 
            add <= "11"; 
	    nWR <= not nWR;				  -- Se cambia la operacion que se va a llevar a cabo
	   else 					  -- Si por el contrario la ultima operacion ha sido una escritura, el siguiente paso es realizar una
	     we <= '1';                                   -- lectura sobre el esclavo I2C
	     add <= "00";
	     dato_w <= "0110111" & '1'; 
             estado <= wr_reg_rd;
             numb_bytes <= "011";
	     nWR <= not nWR;				  -- Se cambia la operacion que se va a llevar a cabo 
	   end if;

          else
            numb_bytes <= numb_bytes - 1;                 -- Si no se han leido todos los bytes, se decrementan el numero de bytes y se lee el siguiente byte

          end if;

      end case;
    end if;
  end process;

-------------------------------SOLUCION DE EXAMEN PARA PRIORIDADES------------------------------------------------------
process(clk, nRst)
begin 
  if nRst = '0' then 
     estado_pulso <= inactivos;

 elsif clk'event and clk = '1' then 
    case estado_pulso is 
       when inactivos =>
          if sens_cap(0) = '1' then
             estado_pulso <= p0_on;
         elsif sens_cap(1) = '1' then
             estado_pulso <= p1_on; 
         end if;
      when p0_on => 
          if sens_cap = 0 then 
             estado_pulso <=inactivos;

          elsif sens_cap = 2 then 
             estado_pulso <= espera;
          end if;

     when p1_on =>
           if sens_cap = 0 then 
              estado_pulso <= inactivos;
           elsif sens_cap = 1 then 
             estado_pulso <= espera;
           end if;
     when espera => 
           if sens_cap = 0 then
              estado_pulso <= inactivos;
           end if;
     end case;
  end if;
end process;

sens_cap_filtrado <= "01" when estado_pulso = p0_on else
              "10" when estado_pulso = p1_on else
              "00"; 


-----------------------------boton izquierdo cambio de representacion funciona igual---------------------------------------------

-- Conformador de pulsos del sensor capacitivo izquierdo
  process(clk,nRst)
  begin
    if nRst = '0' then
	sens_cap_izq_reg <= '0';

    elsif clk'event and clk = '1' then 
	sens_cap_izq_reg <=  sens_cap_filtrado(1);
     end if;
   end process;
 
   sens_izq_conf <= '1' when sens_cap_izq_reg = '0' and sens_cap_filtrado(1) = '1' else
	            '0';

  -- Flip Flop tipo T para conmutar los grados Kelvin y los grados Celsius  C_K = '0' --> Celsius
  
  process(clk, nRst) 
  begin 
  if nRst = '0' then
      C_K <= '0';
	
   elsif clk'event and clk = '1' then
	 if sens_izq_conf = '1' then     -- Conformador de pulsos
	   C_K <= not C_K;
	  end if;
   end if;
  end process;

-------------------------------------------------------------------------------------------------------------


----------------------------------------------------------------------------------------------------
------------------gestion de sitema para gestionn de pulsos largos y cortos-------------------------

  -- Contador de 4 seg para detectar la pulsacion del sensor capacitivo derecho durante 4 segundos o mas  
  process(clk, nRst)
  begin 
    if nRst = '0' then
	cnt_4s  <=(0 => '1', others => '0');

    elsif clk'event and clk = '1' then 
	 if tic_4seg = '1' or sens_cap_filtrado(0) = '0' then 
		cnt_4s <= (0 => '1', others => '0');
             
       	 elsif tic_125ms = '1' and sens_cap_filtrado(0) = '1' then --
		cnt_4s <= cnt_4s + 1;
                      
  	 end if;
     end if;
  end process;
	
  tic_4seg <=  '1' when cnt_4s = fdc_cnt_4s else
	       '0';
--indica si ha habido pulsacion larga
process(clk, nRst)
begin 
if nRst = '0' then
    pulso_largo_derecho <= '0';
elsif clk'event and clk = '1' then
  if tic_4seg = '1' then
    pulso_largo_derecho <= '1'; 
  elsif reset_pulso_largo = '1' then
    pulso_largo_derecho <= '0'; 
  end if;
end if;
end process;

--automata para gestonar el pulsado corto

process(clk, nRst)
begin 
if nRst = '0' then 
    estado_boton <= espera_activo;
    inc_periodo <= '0';
    reset_pulso_largo <= '0';
elsif clk'event and clk = '1' then
 case estado_boton is 
      when espera_activo =>
             inc_periodo <= '0';
            
           if sens_cap_filtrado(0) = '1' then 
             reset_pulso_largo <= '1';
             estado_boton <= espera_desactivo;
           end if;
      when espera_desactivo =>
            reset_pulso_largo <= '0';
           if sens_cap_filtrado(0) = '0' then 
             if pulso_largo_derecho = '0' then
                inc_periodo <= '1';
             else 
                inc_periodo <= '0';
             end if;
               
               estado_boton <= espera_activo;
           end if;
   end case;
end if;
end process;
  

---------------------------------contador de 5 a 25 timer variable---------------------------------------------------
--process(nRst, clk)
--begin
--if nRst = '0' then
--   cnt_mod_25 <= "00101";
--elsif clk'event and clk = '1' then 
--  if inc_periodo = '1' then
--  cnt_mod_25 <= cnt_mod_25 + 1;
--  elsif tic_mod_25 = '1' then
--  cnt_mod_25 <= "00101";
--  end if;
--end if;
--end process;
--
--tic_mod_25 <= '1' when cnt_mod_25 = "11001" else
--              '0';
--
-- prueba
 process(clk, nRst) 
  begin 
  if nRst = '0' then
      cnt_mod_25 <= "00101";
	
   elsif clk'event and clk = '1' then
	 if inc_periodo = '1' then     -- Conformador de pulsos
	   cnt_mod_25 <= cnt_mod_25 + 1;
         elsif cnt_mod_25 = "10101" then
            cnt_mod_25 <= "00101";
      
	  end if;
   end if;
  end process;
 
-------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------------------------  
  -- Flip Flop tipo T para conmutar los el valor de la se�al on/off que en enciende o apaga los displays
   process(clk, nRst) 
   begin 
   if nRst = '0' then
      on_off <= '0';	
    elsif clk'event and clk = '1' then
       if tic_4seg = '1' then
          on_off <= not on_off;
       end if;
     end if;
   end process;

 
  
  -- Proceso que carga el dato de temperatura leido del periferico SPI cuando finaliza la transmision
  process(clk, nRst)
  begin
    if nRst = '0' then
       temperatura <= X"0000";

    elsif clk'event and clk = '1' then                                                                
       if fin_tx_temp = '1' then  
           temperatura <= dato_temp;
	 end if;
    end if;
  end process;

  -- Conversion de temperatura: (T(14 bits) / 2**5)

  -- Temperatura: 
 
  
  datoT    <= temperatura(15 downto 7);  -- temperatura/32 .... 9 bits
  sgn_T <= '0' when temperatura(15)= '0' else      -- sgn_T = '0' -- Temperatura positiva  sgn_T = '1' Temperatura negativa
           '1';
  temp_bin <= datoT when sgn_T = '0' and C_K = '0' else
	      not datoT + 1 when sgn_T = '1' and C_K = '0' else
	      273 + datoT when sgn_T = '0' and C_K = '1'   else  -- 9 Bits
              273 - (not datoT + 1); 
  -------------------------------------------------------------------------------------------------------------
--A�ADIR EL CODIFGO QUE CALCULE LA PARTE FRACCIONARIA EN BCD--A�ADIDO
 t_decimas_bcd <= "000" when temperatura(6) = '0' else
                  "101" when temperatura(6) = '1' else 
                  "XXX";
------------------------------------------------------------------------------------------------------------------         

  -- Conversion de temp_bin a BCD

  -- Centena: Los dos bits de mayor peso deben sumar 96 y alguno de los 
  -- de peso >= 4 restantes deben valer 1

  t_centenas_BCD <= "100" when temp_bin_reg >= 400			  else
		    "011" when temp_bin_reg >= 300 and temp_bin_reg < 400 else
                    "010" when temp_bin_reg >= 200 and temp_bin_reg < 300 else
                    "001" when temp_bin_reg >= 100 and temp_bin_reg < 200 else 
                    "000";

  -- Decenas + Unidades en BN
  t_DU <= temp_bin_reg - 400 when t_centenas_BCD = "100" else
 	  temp_bin_reg - 300 when t_centenas_BCD = "011" else
          temp_bin_reg - 200 when t_centenas_BCD = "010" else
          temp_bin_reg - 100 when t_centenas_BCD = "001" else
          temp_bin_reg;

  -- bit 6 -> d64 (4), bit 5 -> d32 (2), bit 4 -> d16 (6), bit 3 -> d8, bit 2, 1, 0 -> d4, d2, d1
  -- Sumo las unidades en binario:
  --          ((3) -> 8 + (6) -> 4 + (1:0) -> 3) +       ((4) -> 6)       +  ((2) -> 4 + (5) -> 2)
  t_sum_bin_1 <= ('0'&t_DU(3)&t_DU(6)&t_DU(1 downto 0)) + ("00"&t_DU(4)&t_DU(4)&'0') + ("00"&t_DU(2)&t_DU(5)&'0');

  -- Calculo el acarreo para las decenas:
  t_carry_BCD <= "00" when t_sum_bin_1 < 10 else
                 "01" when t_sum_bin_1 < 20 else
                 "10";

  -- Calculo las unidades en decimal
  t_unidades_BCD <= t_sum_bin_1(3 downto 0)      when t_carry_BCD = 0 else
                    t_sum_bin_1(3 downto 0) + 6  when t_carry_BCD = 1 else
                    t_sum_bin_1(3 downto 0) + 12;

  -- Calculo las decenas (son <= 9)
  -- bit 6 -> d64 (6), bit 5 -> d32 (3), bit 4 -> d16 (1), resto 0
  --              ((6) -> 6 + (4) -> 1)  +     ((5) -> 3)     + acarreo unidades
  t_decenas_BCD <= ('0'&t_DU(6)&t_DU(6)&t_DU(4)) + ("00"&t_DU(5)&t_DU(5)) + t_carry_BCD;

  temp_BCD <= '0'&t_centenas_BCD & t_decenas_BCD & t_unidades_BCD & '0'&t_decimas_BCD;--a�adido
  
  -- Proceso para registrar la temperatura en binario y realizar una segmentacion.
  process(clk, nRst)
  begin
  if nRst = '0' then
   temp_bin_reg <= (others => '0');
   
   elsif clk'event and clk = '1' then
     temp_bin_reg <= temp_bin;
   end if;
  end process;




--salida del led que se enciende y apaga 8 veces por segundo cada vez que se analiza el estado del sensor------------------
--process(clk, nRst)
--  begin
--if nRst = '0' then 
--   salida_led <= '0';
--elsif clk'event and clk = '1' then 
--   if tic_125ms = '1' then 
--      salida_led <= not salida_led;
--   end if; 
--end if;
--end process;

------------------------------------------------------------------------------   
end rtl;