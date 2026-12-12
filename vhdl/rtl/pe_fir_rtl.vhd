--------------------------------------------------------------------------------
-- PE du FIR (Lab B1/B3) passe en 16 bits
--   out_s = i_s + i_x * w     (x : Fix16,14, w : Fix16,13, somme : Fix32,27)
--   out_x = i_x retarde d'un coup d'horloge
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity pe_fir_rtl is
  port ( i_x   : in  std_logic_vector(15 downto 0);
         w     : in  std_logic_vector(15 downto 0);
         i_s   : in  std_logic_vector(31 downto 0);
         clk   : in  std_logic;
         reset : in  std_logic;
         out_x : out std_logic_vector(15 downto 0);
         out_s : out std_logic_vector(31 downto 0)
       );
end pe_fir_rtl;

architecture structurelle of pe_fir_rtl is

  component add_rtl
    generic (N : integer := 16);
    port ( i_a, i_b : in  std_logic_vector(N-1 downto 0);
           reset    : in  std_logic;
           out_c    : out std_logic_vector(N-1 downto 0)
         );
  end component;

  component mult_rtl
    generic (N : integer := 16);
    port ( i_a, i_b : in  std_logic_vector(N-1 downto 0);
           reset    : in  std_logic;
           out_c    : out std_logic_vector(2*N-1 downto 0)
         );
  end component;

  component reg_rtl
    generic (N : integer := 8);
    port ( i_r        : in  std_logic_vector(N-1 downto 0);
           reset, clk : in  std_logic;
           out_r      : out std_logic_vector(N-1 downto 0)
         );
  end component;

  signal produit : std_logic_vector(31 downto 0);

begin

  U_REG : reg_rtl
    generic map (N => 16)
    port map ( i_r => i_x, reset => reset, clk => clk, out_r => out_x );

  U_MULT : mult_rtl
    generic map (N => 16)
    port map ( i_a => i_x, i_b => w, reset => reset, out_c => produit );

  U_ADD : add_rtl
    generic map (N => 32)
    port map ( i_a => i_s, i_b => produit, reset => reset, out_c => out_s );

end structurelle;
