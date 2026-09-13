import { Injectable, Logger } from '@nestjs/common';

@Injectable()
export class MailService {
  private readonly logger = new Logger(MailService.name);

  async sendPasswordReset(email: string, token: string) {
    this.logger.log(`Password reset for ${email}: token=${token}`);
  }

  async sendInvitation(to: string, token: string) {
    this.logger.log(`Invitation to ${to}: token=${token}`);
  }
}
