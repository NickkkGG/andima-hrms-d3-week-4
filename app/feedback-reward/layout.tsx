import HrmsShell from "@/components/hrms/HrmsShell";
import { shellContentClass } from "@/components/ui/styles";
import { getFeedbackContext } from "@/utils/feedback-reward";

export default async function FeedbackRewardLayout({ children }: { children: React.ReactNode }) {
  const { user, access } = await getFeedbackContext();
  return (
    <HrmsShell
      userEmail={user.email}
      userRole={access.app_role}
      pageTitle="Feedback & Reward"
      feedbackLoading
      contentClassName="bg-white px-4 py-6 sm:px-6 lg:px-8 lg:py-8"
    >
      <div className={shellContentClass}>{children}</div>
    </HrmsShell>
  );
}
