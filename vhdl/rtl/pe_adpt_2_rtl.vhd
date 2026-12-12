--------------------------------------------------------------------------------
-- PE2 du LMS : mise a jour d'un coefficient (Lab B3, version 16 bits)
--   acc <= acc + x * mue          (Fix32,29, accumulateur sature)
--   w    = 16 bits du haut de acc (Fix16,13)
--   out_reg = x retarde d'un coup d'horloge
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity pe_adpt_2_rtl is
  port ( i_x       : in  std_logic_vector(15 downto 0);
         out_tronc : in  std_logic_vector(15 downto 0);
         clk       : in  std_logic;
         reset     : in  std_logic;
         out_reg   : out std_logic_vector(15 downto 0);
         w         : out std_logic_vector(15 downto 0)
       );
end pe_adpt_2_rtl;

architecture pe_lms_2 of pe_adpt_2_rtl is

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

  component tronc_rtl
    generic (NIN : integer := 32; NOUT : integer := 16; LSB : integer := 16);
    port ( i_a   : in  std_logic_vector(NIN-1 downto 0);
           out_b : out std_logic_vector(NOUT-1 downto 0)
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
  signal somme   : std_logic_vector(31 downto 0);
  signal acc     : std_logic_vector(31 downto 0);

begin

  MUL1 : mult_rtl
    generic map (N => 16)
    port map ( i_a => i_x, i_b => out_tronc, reset => reset, out_c => produit );

  ADD1 : add_rtl
    generic map (N => 32)
    port map ( i_a => produit, i_b => acc, reset => reset, out_c => somme );

  REG2 : reg_rtl
    generic map (N => 32)
    port map ( i_r => somme, reset => reset, clk => clk, out_r => acc );

  TRONC1 : tronc_rtl
    generic map (NIN => 32, NOUT => 16, LSB => 16)
    port map ( i_a => acc, out_b => w );

  REG1 : reg_rtl
    generic map (N => 16)
    port map ( i_r => i_x, reset => reset, clk => clk, out_r => out_reg );

end pe_lms_2;
