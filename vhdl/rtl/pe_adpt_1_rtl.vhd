--------------------------------------------------------------------------------
-- PE1 du LMS : erreur et produit mu*e (Lab B3, version 16 bits)
--   e   = d - y                    (Fix16,14, soustraction saturee)
--   mue = tronc(mu * e)            (Fix32,28 -> Fix16,15)
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity pe_adpt_1_rtl is
  port ( i_x_ref   : in  std_logic_vector(15 downto 0);
         out_x_est : in  std_logic_vector(15 downto 0);
         mu        : in  std_logic_vector(15 downto 0);
         reset     : in  std_logic;
         out_tronc : out std_logic_vector(15 downto 0)
       );
end pe_adpt_1_rtl;

architecture pe_lms_1 of pe_adpt_1_rtl is

  component tronc_rtl
    generic (NIN : integer := 32; NOUT : integer := 16; LSB : integer := 16);
    port ( i_a   : in  std_logic_vector(NIN-1 downto 0);
           out_b : out std_logic_vector(NOUT-1 downto 0)
         );
  end component;

  component sous_rtl
    generic (N : integer := 8);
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

  signal erreur  : std_logic_vector(15 downto 0);
  signal produit : std_logic_vector(31 downto 0);

begin

  SOUS1 : sous_rtl
    generic map (N => 16)
    port map ( i_a => i_x_ref, i_b => out_x_est, reset => reset, out_c => erreur );

  MULT1 : mult_rtl
    generic map (N => 16)
    port map ( i_a => mu, i_b => erreur, reset => reset, out_c => produit );

  TRONC2 : tronc_rtl
    generic map (NIN => 32, NOUT => 16, LSB => 13)
    port map ( i_a => produit, out_b => out_tronc );

end pe_lms_1;
