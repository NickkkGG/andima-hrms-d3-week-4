"use client";

import { ChevronDown } from "lucide-react";
import { KeyboardEvent, useCallback, useEffect, useId, useLayoutEffect, useMemo, useRef, useState } from "react";

// BUG-D3-036: a native <select> opens an OS-drawn list whose height the page
// cannot control (24 hours fill most of the screen on Windows Chrome). This
// listbox keeps the list to a fixed height with its own scroll. It is placed
// with position: fixed so the ticket panel's overflow never clips it, and it
// opens upward when there is not enough room below the trigger.

const LIST_MAX_HEIGHT = 192; // about six options
const GAP = 4;

type Placement = { left: number; top: number; minWidth: number; upward: boolean };

export default function TimeSelect({
  value,
  options,
  onChange,
  ariaLabel,
  placeholder = "--",
  disabled = false,
  className = "",
}: {
  value: string;
  options: readonly string[];
  onChange: (next: string) => void;
  ariaLabel: string;
  placeholder?: string;
  disabled?: boolean;
  className?: string;
}) {
  const listId = useId();
  const triggerRef = useRef<HTMLButtonElement>(null);
  const listRef = useRef<HTMLUListElement>(null);
  const [open, setOpen] = useState(false);
  const [placement, setPlacement] = useState<Placement | null>(null);
  // "" is the empty choice shown as the placeholder, so the value can be cleared.
  const choices = useMemo(() => ["", ...options], [options]);
  const [activeIndex, setActiveIndex] = useState(() => Math.max(0, choices.indexOf(value)));

  const place = useCallback(() => {
    const trigger = triggerRef.current;
    if (!trigger) return;
    const rect = trigger.getBoundingClientRect();
    const roomBelow = window.innerHeight - rect.bottom;
    const upward = roomBelow < LIST_MAX_HEIGHT + GAP && rect.top > roomBelow;
    setPlacement({
      left: rect.left,
      top: upward ? rect.top - GAP : rect.bottom + GAP,
      minWidth: rect.width,
      upward,
    });
  }, []);

  const close = useCallback((returnFocus: boolean) => {
    setOpen(false);
    if (returnFocus) triggerRef.current?.focus();
  }, []);

  const openList = useCallback(() => {
    if (disabled) return;
    setActiveIndex(Math.max(0, choices.indexOf(value)));
    place();
    setOpen(true);
  }, [choices, disabled, place, value]);

  const choose = useCallback((index: number) => {
    onChange(choices[index]);
    close(true);
  }, [choices, close, onChange]);

  // Keep the list attached to the trigger while the page or the panel scrolls.
  useEffect(() => {
    if (!open) return;
    const onMove = () => place();
    const onPointerDown = (event: PointerEvent) => {
      const target = event.target as Node;
      if (triggerRef.current?.contains(target) || listRef.current?.contains(target)) return;
      close(false);
    };
    window.addEventListener("scroll", onMove, true);
    window.addEventListener("resize", onMove);
    document.addEventListener("pointerdown", onPointerDown);
    return () => {
      window.removeEventListener("scroll", onMove, true);
      window.removeEventListener("resize", onMove);
      document.removeEventListener("pointerdown", onPointerDown);
    };
  }, [close, open, place]);

  // Show the active option without scrolling the page itself.
  useLayoutEffect(() => {
    if (!open) return;
    const list = listRef.current;
    const option = list?.children[activeIndex] as HTMLElement | undefined;
    if (!list || !option) return;
    if (option.offsetTop < list.scrollTop) list.scrollTop = option.offsetTop;
    else if (option.offsetTop + option.offsetHeight > list.scrollTop + list.clientHeight) {
      list.scrollTop = option.offsetTop + option.offsetHeight - list.clientHeight;
    }
  }, [activeIndex, open]);

  useEffect(() => {
    if (open) listRef.current?.focus({ preventScroll: true });
  }, [open]);

  function onTriggerKeyDown(event: KeyboardEvent<HTMLButtonElement>) {
    if (["ArrowDown", "ArrowUp", "Enter", " "].includes(event.key)) {
      event.preventDefault();
      openList();
    }
  }

  function onListKeyDown(event: KeyboardEvent<HTMLUListElement>) {
    const last = choices.length - 1;
    if (event.key === "ArrowDown") setActiveIndex((index) => Math.min(last, index + 1));
    else if (event.key === "ArrowUp") setActiveIndex((index) => Math.max(0, index - 1));
    else if (event.key === "Home") setActiveIndex(0);
    else if (event.key === "End") setActiveIndex(last);
    else if (event.key === "PageDown") setActiveIndex((index) => Math.min(last, index + 6));
    else if (event.key === "PageUp") setActiveIndex((index) => Math.max(0, index - 6));
    else if (event.key === "Enter" || event.key === " ") choose(activeIndex);
    else if (event.key === "Escape") close(true);
    else if (event.key === "Tab") { close(false); return; }
    else if (/^[0-9]$/.test(event.key)) {
      // Typing a digit jumps to the first option that starts with it.
      const match = choices.findIndex((choice) => choice.startsWith(event.key));
      if (match >= 0) setActiveIndex(match);
    } else return;
    event.preventDefault();
  }

  return (
    <>
      <button
        ref={triggerRef}
        type="button"
        aria-label={ariaLabel}
        aria-haspopup="listbox"
        aria-expanded={open}
        aria-controls={open ? listId : undefined}
        disabled={disabled}
        onClick={() => (open ? close(false) : openList())}
        onKeyDown={onTriggerKeyDown}
        className={`inline-flex shrink-0 items-center justify-between gap-1 ${className}`}
      >
        <span className={value ? "" : "text-slate-400"}>{value || placeholder}</span>
        <ChevronDown size={12} aria-hidden="true" className={`text-slate-400 transition-transform ${open ? "rotate-180" : ""}`} />
      </button>
      {open && placement && (
        <ul
          ref={listRef}
          id={listId}
          role="listbox"
          aria-label={ariaLabel}
          aria-activedescendant={`${listId}-${activeIndex}`}
          tabIndex={-1}
          onKeyDown={onListKeyDown}
          style={{
            position: "fixed",
            left: placement.left,
            top: placement.top,
            minWidth: placement.minWidth,
            maxHeight: LIST_MAX_HEIGHT,
            transform: placement.upward ? "translateY(-100%)" : undefined,
          }}
          className="z-[70] overflow-y-auto overscroll-contain rounded-xl border border-slate-200 bg-white p-1 text-xs font-semibold tabular-nums text-slate-700 shadow-lg outline-none"
        >
          {choices.map((choice, index) => {
            const selected = choice === value;
            const active = index === activeIndex;
            return (
              <li
                key={choice || "empty"}
                id={`${listId}-${index}`}
                role="option"
                aria-selected={selected}
                onPointerEnter={() => setActiveIndex(index)}
                onClick={() => choose(index)}
                className={`cursor-pointer rounded-lg px-3 py-1.5 text-center ${selected ? "bg-[#3B6FF5] text-white" : active ? "bg-blue-50 text-[#1F4FD1]" : choice ? "" : "text-slate-400"}`}
              >
                {choice || placeholder}
              </li>
            );
          })}
        </ul>
      )}
    </>
  );
}
