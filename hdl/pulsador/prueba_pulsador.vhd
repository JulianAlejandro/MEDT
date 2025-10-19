
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;


entity prueba_pulsador is port(
    clk               : in std_logic;
    nRst              : in std_logic;
    tic_125ms:         in std_logic;
    sens_cap_filtrado          : in std_logic;

    pulso_corto          : buffer std_logic;
    tic_4seg          : buffer std_logic
    );  
end entity;


architecture rtl of prueba_pulsador is
  

--señal de control de multiplexacio
  signal cnt_4s:  std_logic_vector(5 downto 0);
  
  type t_estado_boton is (espera_activo, espera_desactivo);
  signal estado_boton: t_estado_boton;

  signal pulsado_largo_derecho: std_logic;

  signal indica_fin: std_logic;
 
 



begin

--  -- Contador de 4 seg para detectar la pulsacion del sensor capacitivo derecho durante 4 segundos o mas  
  process(clk, nRst)
  begin 
    if nRst = '0' then
	cnt_4s  <=(0 => '1', others => '0');
       

    elsif clk'event and clk = '1' then 
	 if tic_4seg = '1' or sens_cap_filtrado = '0' then 
		cnt_4s <= (0 => '1', others => '0');
                  
	 elsif tic_125ms = '1' and sens_cap_filtrado = '1' then --
		cnt_4s <= cnt_4s + 1;
                      
  	 end if;
     end if;
  end process;
	
  tic_4seg <=  '1' when cnt_4s = 32 else
	       '0';


process(clk, nRst)
begin 
if nRst = '0' then
    pulsado_largo_derecho <= '0';
elsif clk'event and clk = '1' then
  if tic_4seg = '1' then
    pulsado_largo_derecho <= '1'; 
 elsif indica_fin = '1' then
   pulsado_largo_derecho <= '0';  
  end if;
end if;
end process;



process(clk, nRst)
begin 
if nRst = '0' then 
    estado_boton <= espera_activo;
    pulso_corto <= '0';
    indica_fin <= '0';
elsif clk'event and clk = '1' then
   case estado_boton is 
      when espera_activo =>
             pulso_corto <= '0';
            
           if sens_cap_filtrado = '1' then 
             indica_fin <= '1';
             estado_boton <= espera_desactivo;
           end if;
      when espera_desactivo =>
            indica_fin <= '0';
           if sens_cap_filtrado = '0' then 
             if pulsado_largo_derecho = '0' then
                pulso_corto <= '1';
             else 
                pulso_corto <= '0';
             end if;
               
               estado_boton <= espera_activo;
           end if;
   end case;
end if;
end process;

end rtl;
  