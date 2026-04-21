import {
  Controller,
  Post,
  Get,
  Body,
  UseGuards,
  Req,
  HttpCode,
  HttpStatus,
  Res,
} from '@nestjs/common';
import { Response } from 'express';
import { AuthService } from './auth.service';
import { LoginRequestDto } from '../../dto/login-request.dto';
import { RefreshTokenDto } from '../../dto/refresh-token.dto';
import { LogoutDto } from '../../dto/logout.dto';
import { JwtAuthGuard } from './guards/jwt-auth.guard';
import { envConfig } from '../../config/env.config';

@Controller()
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Post('login')
  @HttpCode(HttpStatus.OK)
  async login(
    @Body() loginDto: LoginRequestDto,
    @Res({ passthrough: true }) response: Response,
  ) {
    const result = await this.authService.login(loginDto);

    response.cookie('accessToken', result.accessToken, {
      httpOnly: true,
      secure: envConfig.nodeEnv === 'production',
      sameSite: 'strict',
      maxAge: 15 * 60 * 1000,
    });

    response.cookie('refreshToken', result.refreshToken, {
      httpOnly: true,
      secure: envConfig.nodeEnv === 'production',
      sameSite: 'strict',
      maxAge: 7 * 24 * 60 * 60 * 1000,
    });

    return result;
  }

  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  async refresh(
    @Body() refreshTokenDto: RefreshTokenDto,
    @Res({ passthrough: true }) response: Response,
  ) {
    const result = await this.authService.refresh(refreshTokenDto.refreshToken);

    response.cookie('accessToken', result.accessToken, {
      httpOnly: true,
      secure: envConfig.nodeEnv === 'production',
      sameSite: 'strict',
      maxAge: 15 * 60 * 1000,
    });

    return result;
  }

  @Post('logout')
  @HttpCode(HttpStatus.OK)
  async logout(
    @Body() logoutDto: LogoutDto,
    @Res({ passthrough: true }) response: Response,
  ) {
    await this.authService.logout(logoutDto.refreshToken);

    response.clearCookie('accessToken');
    response.clearCookie('refreshToken');

    return { message: 'Logged out successfully' };
  }

  @Get('auth')
  @UseGuards(JwtAuthGuard)
  @HttpCode(HttpStatus.OK)
  async validateAuth(@Req() req) {
    return {
      valid: true,
      userId: req.user.userId,
      username: req.user.username,
    };
  }
}
