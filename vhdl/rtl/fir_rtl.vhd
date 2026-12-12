--------------------------------------------------------------------------------
-- FIR a 5 coefficients construit avec 5 PE (Lab B1/B3), version 16 bits
--   chaine de retard      : x[n] -> x[n-1] -> ... -> x[n-4]   (16 bits)
--   chaine d'accumulation : 0 -> S1 -> ... -> Sout            (32 bits, Fix32,27)
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity fir_rtl is
  port ( i_x1   : in  std_logic_vector(15 downto 0);
         w1     : in  std_logic_vector(15 downto 0);
         w2     : in  std_logic_vector(15 downto 0);
         w3     : in  std_logic_vector(15 downto 0);
         w4     : in  std_logic_vector(15 downto 0);
         w5     : in  std_logic_vector(15 downto 0);
         clk    : in  std_logic;
         reset  : in  std_logic;
         out_s5 : out std_logic_vector(31 downto 0)
       );
end fir_rtl;

architecture structurelle of fir_rtl is

  component pe_fir_rtl
    port ( i_x   : in  std_logic_vector(15 downto 0);
           w     : in  std_logic_vector(15 downto 0);
           i_s   : in  std_logic_vector(31 downto 0);
           clk   : in  std_logic;
           reset : in  std_logic;
           out_x : out std_logic_vector(15 downto 0);
           out_s : out std_logic_vector(31 downto 0)
         );
  end component;

  signal x2, x3, x4, x5 : std_logic_vector(15 downto 0);
  signal s1, s2, s3, s4 : std_logic_vector(31 downto 0);
  signal zero32 : std_logic_vector(31 downto 0) := (others => '0');

begin

  PE1 : pe_fir_rtl
    port map ( i_x => i_x1, w => w1, i_s => zero32, clk => clk, reset => reset,
               out_x => x2, out_s => s1 );

  PE2 : pe_fir_rtl
    port map ( i_x => x2, w => w2, i_s => s1, clk => clk, reset => reset,
               out_x => x3, out_s => s2 );

  PE3 : pe_fir_rtl
    port map ( i_x => x3, w => w3, i_s => s2, clk => clk, reset => reset,
               out_x => x4, out_s => s3 );

  PE4 : pe_fir_rtl
    port map ( i_x => x4, w => w4, i_s => s3, clk => clk, reset => reset,
               out_x => x5, out_s => s4 );

  PE5 : pe_fir_rtl
    port map ( i_x => x5, w => w5, i_s => s4, clk => clk, reset => reset,
               out_x => open, out_s => out_s5 );

end structurelle;
