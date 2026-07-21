#include "stm8s_clk.h"

void CLK_HSIPrescalerConfig(CLK_Prescaler_TypeDef HSIPrescaler)
{
  /* check the parameters */
  assert_param(IS_CLK_HSIPRESCALER_OK(HSIPrescaler));

  /* Clear High speed internal clock prescaler */
  CLK->CKDIVR &= (uint8_t)(~CLK_CKDIVR_HSIDIV);

  /* Set High speed internal clock prescaler */
  CLK->CKDIVR |= (uint8_t)HSIPrescaler;
}

/* This project only ever runs off HSI (no clock-source switching, no HSE/LSI
 * use), so only the HSI divider path is implemented - matches the actual
 * hardware config instead of pulling in the full multi-source switch logic. */
uint32_t CLK_GetClockFreq(void)
{
  uint8_t hsidiv = (uint8_t)((CLK->CKDIVR & CLK_CKDIVR_HSIDIV) >> 3);

  return (uint32_t)(HSI_VALUE >> hsidiv);
}

/************************ (C) COPYRIGHT STMicroelectronics *****END OF FILE****/
