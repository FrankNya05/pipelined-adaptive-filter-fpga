-- Troncature : garde NOUT bits de i_a a partir du bit LSB
-- (au Lab B3 on gardait toujours la moitie haute ; ici la position depend du format vise)
library ieee;
use ieee.std_logic_1164.all;

entity tronc_rtl is
  generic (NIN  : integer := 32;
           NOUT : integer := 16;
           LSB  : integer := 16);
  port ( i_a   : in  std_logic_vector(NIN-1 downto 0);
         out_b : out std_logic_vector(NOUT-1 downto 0)
       );
end tronc_rtl;

architecture tronquage of tronc_rtl is
begin
  out_b <= i_a(LSB+NOUT-1 downto LSB);
end tronquage;
