import type { MetadataRoute } from 'next';
import { source } from '@/lib/source';
import { siteUrl } from '@/lib/shared';
import pageDates from '@/generated/page-dates.json';

const dates = pageDates as Record<string, string>;

export default function sitemap(): MetadataRoute.Sitemap {
  return source.getPages().map((page) => ({
    url: new URL(page.url, siteUrl).toString(),
    lastModified: dates[page.path],
  }));
}
