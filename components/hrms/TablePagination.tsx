"use client";

import { ChevronLeft, ChevronRight } from "lucide-react";
import { useLanguage } from "@/components/i18n/LanguageProvider";
import Select from "@/components/ui/Select";
import { pageList, paginationClass as p } from "@/components/ui/pagination";

// Rows per page. Capped at 25: the tables keep the height of a full page (see
// useStableTableHeight), and more rows than that no longer fit on one screen.
export const TABLE_PAGE_SIZES = [10, 15, 20, 25] as const;
export const DEFAULT_TABLE_PAGE_SIZE = TABLE_PAGE_SIZES[0];

// Only the sizes that change something for this many rows: every size below
// the row count, plus the first size that shows all rows at once. The size in
// use stays in the list even if a filter has since reduced the rows.
export function pageSizeOptions(totalItems: number, current: number) {
  const sizes: number[] = [];
  for (const size of TABLE_PAGE_SIZES) {
    sizes.push(size);
    if (size >= totalItems) break;
  }
  if (!sizes.includes(current)) sizes.push(current);
  return sizes.sort((a, b) => a - b);
}

type TablePaginationProps = {
  page: number;
  pageSize: number;
  totalItems: number;
  onPageChange: (page: number) => void;
  onPageSizeChange: (pageSize: number) => void;
};

// Table footer used by every D3 table: "Page X of Y | per page [size]" on the
// left, the numbered page capsule on the right. Shown whenever the table has
// rows, so the page size can be changed even when everything fits on one page.
export default function TablePagination({ page, pageSize, totalItems, onPageChange, onPageSizeChange }: TablePaginationProps) {
  const { language } = useLanguage();
  if (totalItems <= 0) return null;

  const isId = language === "id";
  const totalPages = Math.max(1, Math.ceil(totalItems / pageSize));
  const currentPage = Math.min(Math.max(page, 1), totalPages);
  const isFirst = currentPage === 1;
  const isLast = currentPage === totalPages;
  const sizes = pageSizeOptions(totalItems, pageSize);

  return (
    <div className="border-t border-slate-200 bg-slate-50/70 p-3">
      <nav aria-label={isId ? "Navigasi halaman tabel" : "Table page navigation"} className="flex flex-col items-center justify-between gap-3 rounded-xl border border-slate-200 bg-white px-4 py-2.5 text-xs text-slate-600 sm:flex-row">
        <div className="flex flex-wrap items-center justify-center gap-x-3 gap-y-2">
          <p className="font-medium text-slate-500" aria-live="polite">
            {isId ? "Halaman" : "Page"} <span className={p.number}>{currentPage}</span> {isId ? "dari" : "of"} <span className={p.number}>{totalPages}</span>
          </p>
          <span aria-hidden="true" className="h-4 w-px bg-slate-200" />
          <div className="flex items-center gap-2">
            <span className="font-medium text-slate-500">{isId ? "per halaman" : "per page"}</span>
            <Select
              size="sm"
              fullWidth={false}
              className="w-20"
              ariaLabel={isId ? "Jumlah baris per halaman" : "Rows per page"}
              value={String(pageSize)}
              disabled={sizes.length < 2}
              onChange={(next) => onPageSizeChange(Number(next))}
              options={sizes.map((size) => ({ value: String(size), label: String(size) }))}
            />
          </div>
        </div>
        <div className={p.capsule}>
          <button type="button" onClick={() => onPageChange(currentPage - 1)} disabled={isFirst} aria-label={isId ? "Halaman sebelumnya" : "Previous page"} className={`${p.arrow} ${isFirst ? p.arrowDisabled : p.arrowEnabled}`}>
            <ChevronLeft className="size-4" aria-hidden="true" />
          </button>
          <div className="flex items-center gap-1">
            {pageList(currentPage, totalPages).map((item, index) => item === "..." ? (
              <span key={`gap-${index}`} className={p.ellipsis}>...</span>
            ) : (
              <button key={item} type="button" onClick={() => onPageChange(item)} aria-current={item === currentPage ? "page" : undefined} aria-label={`${isId ? "Halaman" : "Page"} ${item}`} className={`${p.page} ${item === currentPage ? p.pageActive : p.pageIdle}`}>
                {item}
              </button>
            ))}
          </div>
          <button type="button" onClick={() => onPageChange(currentPage + 1)} disabled={isLast} aria-label={isId ? "Halaman berikutnya" : "Next page"} className={`${p.arrow} ${isLast ? p.arrowDisabled : p.arrowEnabled}`}>
            <ChevronRight className="size-4" aria-hidden="true" />
          </button>
        </div>
      </nav>
    </div>
  );
}
