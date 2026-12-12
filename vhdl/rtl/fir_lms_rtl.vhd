--------------------------------------------------------------------------------
-- Filtre FIR-LMS du Lab B3 repris en 16 bits pour la comparaison du projet
--   x, d, y : Fix16,14   mu : Fix16,14 (0.25 -> 4096)   w : Fix16,13
-- La sortie du FIR (Fix32,27) est ramenee en Fix16,14 par troncature,
-- comme au labo, puis renvoyee au LMS.
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity fir_lms_rtl is
  port ( i_x       : in  std_logic_vector(15 downto 0);
         i_x_ref   : in  std_logic_vector(15 downto 0);
         mu        : in  std_logic_vector(15 downto 0);
         clk       : in  std_logic;
         reset     : in  std_logic;
         out_x_est : out std_logic_vector(15 downto 0)
       );
end fir_lms_rtl;

architecture fir_lms of fir_lms_rtl is

  component fir_rtl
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
  end component;

  component lms_rtl
    port ( i_x       : in  std_logic_vector(15 downto 0);
           i_x_ref   : in  std_logic_vector(15 downto 0);
           out_x_est : in  std_logic_vector(15 downto 0);
           mu        : in  std_logic_vector(15 downto 0);
           clk       : in  std_logic;
           reset     : in  std_logic;
           w1        : out std_logic_vector(15 downto 0);
           w2        : out std_logic_vector(15 downto 0);
           w3        : out std_logic_vector(15 downto 0);
           w4        : out std_logic_vector(15 downto 0);
           w5        : out std_logic_vector(15 downto 0)
         );
  end component;

  component tronc_rtl
    generic (NIN : integer := 32; NOUT : integer := 16; LSB : integer := 16);
    port ( i_a   : in  std_logic_vector(NIN-1 downto 0);
           out_b : out std_logic_vector(NOUT-1 downto 0)
         );
  end component;

  signal w1, w2, w3, w4, w5 : std_logic_vector(15 downto 0);
  signal somme : std_logic_vector(31 downto 0);
  signal x_est : std_logic_vector(15 downto 0);

begin

  FIR1 : fir_rtl
    port map ( i_x1 => i_x, w1 => w1, w2 => w2, w3 => w3, w4 => w4, w5 => w5,
               clk => clk, reset => reset, out_s5 => somme );

  TRONC_Y : tronc_rtl
    generic map (NIN => 32, NOUT => 16, LSB => 13)
    port map ( i_a => somme, out_b => x_est );

  LMS1 : lms_rtl
    port map ( i_x => i_x, i_x_ref => i_x_ref, out_x_est => x_est, mu => mu,
               clk => clk, reset => reset,
               w1 => w1, w2 => w2, w3 => w3, w4 => w4, w5 => w5 );

  out_x_est <= x_est;

end fir_lms;
