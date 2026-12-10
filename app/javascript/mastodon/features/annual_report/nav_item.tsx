import { useCallback } from 'react';
import type { FC } from 'react';

import { FormattedMessage } from 'react-intl';

import { PlanetIcon } from '@phosphor-icons/react';

import { openModal } from '@/mastodon/actions/modal';
import { Badge } from '@/mastodon/components/badge';
import { NavigationLink } from '@/mastodon/features/navigation_panel/navigation_link';
import { useAppDispatch, useAppSelector } from '@/mastodon/store';

// フォーク改変（#1038）: 上流は旧ナビの削除（#41635）でこの部品を新ナビへ移しておらず、
// Wrapstodon の入口がホームのお知らせ枠（一度開くと二度と出ない）だけになっていた。
// 新ナビの `NavigationLink` で描き直し、ナビ（navigation_panel/index.tsx）に置く。
// 表示条件（期間中・作れる条件を満たす人だけ）は上流の部品のまま。
export const AnnualReportNavItem: FC = () => {
  const { state, year } = useAppSelector((state) => state.annualReport);

  const dispatch = useAppDispatch();
  const handleClick = useCallback(() => {
    dispatch(openModal({ modalType: 'ANNUAL_REPORT', modalProps: {} }));
  }, [dispatch]);

  if (!year || !state || state === 'ineligible') {
    return null;
  }

  return (
    <NavigationLink as='button' icon={PlanetIcon} onClick={handleClick}>
      Wrapstodon {year}{' '}
      <Badge
        variant='accent'
        label={
          <FormattedMessage
            id='annual_report.nav_item.badge'
            defaultMessage='New'
          />
        }
      />
    </NavigationLink>
  );
};
