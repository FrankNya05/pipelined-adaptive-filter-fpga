-- Multiplieur signe N x N -> 2N bits
-- Repris du Lab B3, mais sans le decalage d'un bit : en 16 bits les formats
-- des deux operandes ne sont plus les memes (Fix16,14 et Fix16,13), on garde
-- le produit complet et c'est le bloc tronc qui choisit les bits a garder.
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_signed.all;

entity mult_rtl is
  generic (N : integer := 16);
  port ( i_a, i_b : in  std_logic_vector(N-1 downto 0);
         reset    : in  std_logic;
         out_c    : out std_logic_vector(2*N-1 downto 0)
       );
  attribute use_dsp : string;
  attribute use_dsp of mult_rtl : entity is "yes";
end mult_rtl;

architecture Multiplication of mult_rtl is
  signal c_temp : std_logic_vector(2*N-1 downto 0);
begin
  c_temp <= i_a * i_b;
  process(c_temp, reset)
  begin
    if reset = '1' then
      out_c <= (others => '0');
    else
      out_c <= c_temp;
    end if;
  end process;
end Multiplication;
