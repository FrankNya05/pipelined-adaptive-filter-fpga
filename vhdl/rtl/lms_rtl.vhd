--------------------------------------------------------------------------------
-- Partie LMS (Lab B3) en 16 bits : 1 PE pour mu*e, 5 PE pour les coefficients
--------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;

entity lms_rtl is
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
end lms_rtl;

architecture lms of lms_rtl is

  component pe_adpt_1_rtl
    port ( i_x_ref   : in  std_logic_vector(15 downto 0);
           out_x_est : in  std_logic_vector(15 downto 0);
           mu        : in  std_logic_vector(15 downto 0);
           reset     : in  std_logic;
           out_tronc : out std_logic_vector(15 downto 0)
         );
  end component;

  component pe_adpt_2_rtl
    port ( i_x       : in  std_logic_vector(15 downto 0);
           out_tronc : in  std_logic_vector(15 downto 0);
           clk       : in  std_logic;
           reset     : in  std_logic;
           out_reg   : out std_logic_vector(15 downto 0);
           w         : out std_logic_vector(15 downto 0)
         );
  end component;

  signal err : std_logic_vector(15 downto 0);
  signal r1, r2, r3, r4 : std_logic_vector(15 downto 0);

begin

  PE2_1 : pe_adpt_2_rtl
    port map ( i_x => i_x, out_tronc => err, clk => clk, reset => reset,
               out_reg => r1, w => w1 );

  PE2_2 : pe_adpt_2_rtl
    port map ( i_x => r1, out_tronc => err, clk => clk, reset => reset,
               out_reg => r2, w => w2 );

  PE2_3 : pe_adpt_2_rtl
    port map ( i_x => r2, out_tronc => err, clk => clk, reset => reset,
               out_reg => r3, w => w3 );

  PE2_4 : pe_adpt_2_rtl
    port map ( i_x => r3, out_tronc => err, clk => clk, reset => reset,
               out_reg => r4, w => w4 );

  PE2_5 : pe_adpt_2_rtl
    port map ( i_x => r4, out_tronc => err, clk => clk, reset => reset,
               out_reg => open, w => w5 );

  PE1_1 : pe_adpt_1_rtl
    port map ( i_x_ref => i_x_ref, out_x_est => out_x_est, mu => mu,
               reset => reset, out_tronc => err );

end lms;
